.PHONY: apply dry-run test test-container scan

# make apply ARGS="--profile work"    first run on the work machine
# make apply ARGS="--upgrade"         update tools and plugins
apply:
	./apply.sh $(ARGS)

dry-run:
	./apply.sh --dry-run $(ARGS)

test:
	bats lib.bats

test-container:
	podman build -f tests/Containerfile -t dotfiles-test .
	podman run --rm -t dotfiles-test

scan:
	./scripts/secret-scan.sh
