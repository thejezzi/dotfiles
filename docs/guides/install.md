# Install the dotfiles

You will link the configuration, install its tools, and check a working Zsh session.

## Before you start

Use Fedora or macOS. Install Bash, Git, Make, and GNU Stow. macOS also needs Homebrew. Fedora
package installation needs sudo.

Back up your current configuration. The setup downloads software and changes `$HOME`.

Check the tools:

```sh
git --version
make --version
stow --version
```

## 1. Clone the repository

```sh
git clone git@github.com:thejezzi/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

The examples use `~/dotfiles`. Another location works too.

## 2. Preview the setup

```sh
make dry-run
```

The first output includes:

```text
DRY RUN: nothing is changed, this shows what a real run would do
Profile: personal, OS: linux
```

macOS shows `OS: macos`.

Read the planned package installations, links, clones, and JSON changes. Checks can use the network.
No file changes are intended.

The setup checks first whether a file blocks a link. A copy that is identical to the repository
file is replaced without asking. Any other blocking file stops the run before anything changes.
Follow [Fix a Stow conflict](fix-stow-conflict.md) and inspect the file before you use `--force`.

The setup does not touch your `~/.gitconfig`.

## 3. Apply the personal profile

```sh
make apply
```

The first run can take a long time because it installs tools and builds Neovim.

Check the final output:

```text
Dotfiles linked, tools installed
```

If a step fails, read its error, fix the cause, and run `make apply` again. Successful earlier steps
stay in place.

## 4. Check the result

Check that `.zshrc` points into the repository:

```sh
readlink ~/.zshrc
```

The output must end with:

```text
packages/common/.zshrc
```

Check Zsh and Oh My Zsh:

```sh
zsh -ic 'echo $ZSH'
```

Expected output:

```text
/home/<you>/.oh-my-zsh
```

Start Zsh:

```sh
zsh
```

The setup does not change your login shell permanently.

## Result

Your configuration is linked. Changes inside linked files now appear in `git status`.

Next: [Edit a dotfile](edit-dotfiles.md).
