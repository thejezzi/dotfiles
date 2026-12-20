# Extend the installer

Use a new module only when a manifest or an existing helper cannot do the job.

You will add a function, call it from `apply.sh`, and test it with a temporary home.

## 1. Create a module

Create `lib/example.sh`:

```bash
# Clone one repository and support normal upgrades.
install_example_checkout() {
  local upgrade="${1:-0}"

  git_sync \
    "https://github.com/owner/repository.git" \
    "$HOME/.local/src/repository" \
    "$upgrade"
}
```

Replace `owner/repository` with the real source. `git_sync` already handles dry runs, clean upgrades,
and existing clones.

Do not run setup commands at the top level of the file. `lib.sh` sources every module before
`apply.sh` starts its steps.

## 2. Call the function

Loading the module does not run the function. Add this line at the correct place in `apply.sh`:

```bash
step "example checkout" install_example_checkout "$upgrade"
```

Run the step after its dependencies. A step that needs Node.js belongs after mise.

## 3. Add a unit test

Add this pattern to `lib.bats`:

```bash
@test "example checkout uses the expected target" {
  git_sync() {
    printf '%s\n' "$2" >"$HOME/target"
  }

  run install_example_checkout 0

  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/target")" = "$HOME/.local/src/repository" ]
}
```

The test setup gives every test a temporary `$HOME`. Replace network commands with stubs or shell
functions.

Also test the installed case, dry run, failure case, and second run when they apply.

## 4. Check the change

```sh
make test
make dry-run
make test-container
```

The container test is slow and uses the network. Use it for real installer changes.

## Rules for setup functions

- Return early when nothing needs changing.
- Use `$HOME` for targets and `$WORKDIR` for repository files.
- Use `mutate` for every state-changing command.
- Return non-zero on failure. Do not hide errors with `|| true`.
- Use the `log_*` helpers instead of plain `echo`.
- Quote paths and keep data in manifests.
- Never print credentials.
- Clean up temporary files.

See [Repository layout](../reference/layout.md#setup-modules) for existing helpers.
