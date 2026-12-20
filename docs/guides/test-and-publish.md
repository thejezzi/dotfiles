# Test and publish a change

You will run the checks, review exactly what you publish, and update another machine.

## 1. Run fast checks

```sh
make scan
make test
make dry-run
markdownlint README.md docs/*.md docs/*/*.md
```

Read every error. A dry run can be limited by missing local tools and existing Stow conflicts.

Then inspect the changes:

```sh
git status --short
git diff --check
git diff
```

Review untracked files directly. Normal `git diff` does not show their contents.

## 2. Test installation changes

For installer, Stow, profile, or rendering changes, also run:

```sh
make test-container
```

This test needs Podman and internet access. It installs real software and builds Neovim.

Test macOS-only behavior on macOS. The GitHub workflow runs manually or on the `macos-smoke` branch.
See [Tests and checks](../reference/testing.md).

## 3. Stage and review

```sh
git add -A
git diff --cached --check
git diff --cached
```

If the staged diff contains an unrelated or private file, unstage it before continuing.

Commit and push:

```sh
git commit -m "Describe the change"
git push
```

## 4. Update another machine

```sh
cd ~/dotfiles
git pull --ff-only
make dry-run
make apply
```

Use `make apply ARGS="--upgrade"` only when you also want existing clones, mise tools, and Neovim
updated.

Do not commit with a failing check that you do not understand.
