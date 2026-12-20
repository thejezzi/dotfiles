# Add a secret

You will add an API key that your shell loads from an encrypted file. The key itself stays outside
the repository.

## Where the name goes

| Key is used on... | Add the name to |
| --- | --- |
| Every machine | `manifest/secrets.tsv` (in the repository) |
| This machine only, for example work keys | `~/.config/dotfiles/secrets.tsv` (not in the repository) |

Names of internal services belong in the local file. The repository may become public.

## 1. Prepare the encrypted file

Create `~/example-service.gpg` with your normal GPG process. It must decrypt without terminal
interaction.

The loader needs `gpg`, and `timeout` (macOS: `gtimeout` from `coreutils`):

```sh
command -v gpg
command -v timeout || command -v gtimeout
```

Check decryption without printing the secret:

```sh
gpg --batch --no-tty -d ~/example-service.gpg >/dev/null
```

## 2. Add only the name

The columns are the environment variable and the GPG file name in `$HOME`:

```sh
mkdir -p ~/.config/dotfiles
printf 'EXAMPLE_SERVICE_TOKEN\texample-service.gpg\n' >> ~/.config/dotfiles/secrets.tsv
```

## 3. Render and test

```sh
make apply
```

Check the loader without reading any secret:

```sh
grep EXAMPLE_SERVICE_TOKEN ~/.config/zsh/conf.d/50-secrets.zsh
```

Check that a new shell receives a value:

```sh
zsh -ic '[[ -n $EXAMPLE_SERVICE_TOKEN ]] && echo loaded'
```

Expected output:

```text
loaded
```

A missing GPG file is skipped with an info message. A new file needs another `make apply`.

Every loaded key is visible to every program you start, including MCP servers. Never commit the GPG
file, the decrypted value, a private key, or shell history. `make scan` does not replace your own
review.
