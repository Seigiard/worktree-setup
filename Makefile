.PHONY: test lint

test:
	tests/setup_test.sh
	bash tests/release_test.sh

lint:
	npm run lint:anti-slop
	rm -rf "$${TMPDIR:-/tmp}/worktree-setup-build"
	bun build --no-bundle --target bun setup.ts --outdir "$${TMPDIR:-/tmp}/worktree-setup-build"
	bash -n tests/setup_test.sh
	bash -n tests/release_test.sh
	bash -n tools/package-cli.sh
