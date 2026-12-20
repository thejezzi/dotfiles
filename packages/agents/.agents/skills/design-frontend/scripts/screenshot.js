#!/usr/bin/env node
const http = require("http");
const fs = require("fs");
const { spawn } = require("child_process");

/**
 * Fast, reliable headless browser screenshot tool with strict timeouts.
 * Usage:
 *   node screenshot.js <url> [outputPath] [--width=440] [--height=1100] [--cookie="name=val"] [--timeout=5000]
 */

const args = process.argv.slice(2);
const url = args[0] || "http://localhost:3000";
const outPath = args[1] && !args[1].startsWith("--") ? args[1] : "/tmp/ui_preview.png";

function getArg(prefix, fallback) {
  const match = args.find(a => a.startsWith(prefix));
  return match ? match.slice(prefix.length) : fallback;
}

const width = parseInt(getArg("--width=", "440"), 10);
const height = parseInt(getArg("--height=", "1100"), 10);
const cookieStr = getArg("--cookie=", "");
const timeoutMs = parseInt(getArg("--timeout=", "5000"), 10);
const port = 9800 + Math.floor(Math.random() * 100);

const chromePath = process.env.CHROME_BIN ||
  (fs.existsSync("/bin/google-chrome") ? "/bin/google-chrome" :
   fs.existsSync("/usr/bin/google-chrome") ? "/usr/bin/google-chrome" :
   fs.existsSync("/usr/bin/chromium") ? "/usr/bin/chromium" : "google-chrome");

const chrome = spawn(chromePath, [
  "--headless=new",
  "--no-sandbox",
  "--disable-gpu",
  `--window-size=${width},${height}`,
  `--remote-debugging-port=${port}`,
  "about:blank"
], { stdio: "ignore" });

const hardTimeout = setTimeout(() => {
  try { chrome.kill(); } catch {}
  console.error(`[screenshot] Timeout of ${timeoutMs}ms exceeded`);
  process.exit(1);
}, timeoutMs);

async function run() {
  await new Promise(r => setTimeout(r, 400));

  const list = await new Promise((resolve, reject) => {
    http.get(`http://127.0.0.1:${port}/json/list`, res => {
      let d = "";
      res.on("data", c => d += c);
      res.on("end", () => resolve(JSON.parse(d)));
    }).on("error", reject);
  });

  const pageTab = list.find(t => t.type === "page") || list[0];
  const ws = new WebSocket(pageTab.webSocketDebuggerUrl);
  await new Promise(r => ws.onopen = r);

  let curId = 1;
  function send(method, params = {}) {
    return new Promise(resolve => {
      const id = curId++;
      const onMsg = (e) => {
        const m = JSON.parse(e.data);
        if (m.id === id) {
          ws.removeEventListener("message", onMsg);
          resolve(m.result);
        }
      };
      ws.addEventListener("message", onMsg);
      ws.send(JSON.stringify({ id, method, params }));
    });
  }

  await send("Network.enable");
  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", {
    width,
    height,
    deviceScaleFactor: 2,
    mobile: width < 768
  });

  if (cookieStr) {
    const [name, ...valParts] = cookieStr.split("=");
    const value = valParts.join("=");
    await send("Network.setCookie", {
      name: name.trim(),
      value: value.trim(),
      url
    });
  }

  await send("Page.navigate", { url });
  await new Promise(r => setTimeout(r, 800));

  const snap = await send("Page.captureScreenshot", {
    format: "png",
    captureBeyondViewport: true
  });

  fs.writeFileSync(outPath, Buffer.from(snap.data, "base64"));
  console.log(`[screenshot] Captured: ${outPath} (${width}x${height})`);

  clearTimeout(hardTimeout);
  ws.close();
  try { chrome.kill(); } catch {}
  process.exit(0);
}

run().catch(err => {
  clearTimeout(hardTimeout);
  try { chrome.kill(); } catch {}
  console.error("[screenshot] Error:", err.message);
  process.exit(1);
});
