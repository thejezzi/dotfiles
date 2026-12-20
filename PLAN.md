# Plan: fix design problems

Source: the ponytail review. Finding numbers (#1 ... #22) refer to that review.
Each phase ends with `make test` and `make dry-run`.

## Decisions

| Question | Decision | Why |
| --- | --- | --- |
| Does the repo manage `.gitconfig`? | **No.** Git stays local on every machine. | A forced link replaced local rules (kdiff3 path, work identity). |
| Load secrets per tool or globally? | **Globally, as today, but from one manifest.** | pi starts the MCP servers, so they inherit the keys either way. A per-tool wrapper adds code and fixes nothing. Instead: pin MCP package versions. |
| Who owns the pi `packages` list? | **Union stays.** | Replacing would delete packages added with `pi install` and dev entries. Only the endless rewrite is fixed. |
| Where do work secret names live? | **Local file `~/.config/dotfiles/secrets.tsv`**, not in the repo. | The names reveal internal services. |
| Work code in `common`? | **Moves to `packages/work/`** (tracked, same as today). | It was already in the tracked `.zshrc`, so nothing new becomes public. |

## Phase 1: data and security bugs (#1, #2, #3, #7, #8, #14)

- `apply_dotfiles`: return 1 when `stow` fails.
- `migrate_stow_links`: a valid link that points elsewhere is a conflict too.
- `--force` never overwrites an existing `.pre-dotfiles` backup. It adds a timestamp.
- `ask`: no Bash 4 syntax (macOS has Bash 3.2).
- `apply.sh` checks conflicts first, before any package install.
- `--profile` accepts only `personal` and `work`.
- `zen_profile`: `return 1` instead of `exit 1`.

## Phase 2: one secret mechanism (#4, #5, #9)

- `manifest/secrets.tsv`: shared keys (`VAR<TAB>file`).
- `~/.config/dotfiles/secrets.tsv`: local keys, same format. The old `work-secrets.tsv` moves here.
- `packages/common/.config/zsh/conf.d/40-secrets.zsh`: the loader. It uses `timeout` or
  `gtimeout`, and works without `zsh-defer`.
- `render_secrets` writes `50-secrets.zsh`, one line per existing GPG file, for every profile.
- Remove the three secret lines from `.zshrc` and `activate_openrouter` from the macOS fragment.
- `coreutils` for macOS (`gtimeout`).
- Pin the MCP packages to exact versions.

## Phase 3: delete and merge (#6, #12, #15, #16, #17)

- Delete `packages/common/.gitconfig`, `render_gitconfig_local`, and their tests.
- Delete `link_pi_skills` (pi reads `~/.agents/skills` itself).
- Delete `say_hello`, `install_bin`, `ensure_in_path`, `mise_use`.
- Move package helpers to `lib/pkg.sh` and Stow helpers to `lib/stow.sh`.
- Delete the identical macOS `opencode.json` and the Stow override.
- Delete `tmux-continuum` (it needs the disabled `tmux-resurrect`).

## Phase 4: work and personal (#10)

- `manifest/Brewfile.work` (Outlook, openfortivpn, etcd). Installed only for the work profile.
- `packages/work/.config/zsh/conf.d/60-work.zsh`: `killforti` and the `check24` project path.
- The unit test no longer creates `packages/work` in the real repo.

## Phase 5: pi merge (#11)

- Compare the merged JSON with the old file after `jq -S` normalization.

## Phase 6: macOS tests (#13)

- Tests set their own OS (`uname` and `is_fedora` stubs). No `realpath --relative-to`.
- The workflow installs `bats-core stow jq` first.
- Check: run the suite with a fake `uname=Darwin`. A real Mac run stays open.

## Phase 7: cleanup (#19, #20, #21)

- Remove the second `compinit` in `.zshrc`.
- Fix the tmux prefix comments and the duplicate Dracula line.
- The secret scan also scans `docs/`.

## Not done

- #18 herdr-prefix upgrade: I cannot tell whether a `git pull` updates the installed mod.
- #22 `latest` pins: needs a decision per tool.
- Aliases `yy`/`y`, `yl`/`yvl`: you may use them.

## Documentation

Update README and the affected guides and reference pages. Search for stale words:
`gitconfig`, `work-secrets`, `link_pi_skills`, `continuum`, `Override`.

## Status

Phases 1 to 7 and the documentation are done. `make test` (50 tests), `make scan`, and Markdown
checks pass. The suite also passes with a fake `uname=Darwin`.

Changes against the plan:

- `migrate_stow_links` also replaces a file that is **identical** to the package file, without
  `--force`. A real home had 35 such copies; only one file differed.
- The check covers **all** packages. Before, the first conflict hid the rest.
- The tutorial `add-work-secret.md` is now `add-secret.md`.

Not run: `make test-container` (slow, needs the network) and anything on a real Mac.
