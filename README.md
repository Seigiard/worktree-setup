# Worktree Setup

`worktree-setup` prepares an existing Git worktree. T3 Code, Claude Code and
your shell can all use one configuration file for every repository.

## Install

Use macOS or Linux with Git, Bun and an `env` command that supports `-S`.
From the root of a pinned checkout or extracted release, run:

```bash
mkdir -p "$HOME/.local/bin" "$HOME/.config/worktree-setup"
ln -s "$PWD/setup.ts" "$HOME/.local/bin/worktree-setup"
touch "$HOME/.config/worktree-setup/config.toml"
```

Keep the directory containing `setup.ts` and `vendor/` in place. Put
`~/.local/bin` on your PATH. Run the executable directly so Bun skips the
current directory's `bunfig.toml` and automatic environment file loading.

If you used the Herdr plugin, copy your existing policy into
`~/.config/worktree-setup/config.toml`. To use another configuration
directory, set `WORKTREE_SETUP_CONFIG_DIR`.

## Run

```bash
worktree-setup <worktree-path> [branch]
```

Pass the root of the new checkout. Supply a branch name only if you want to
allow a configured `fresh-base` reset. For example, a T3 Code project script
can let T3 select the base and run this command on worktree creation:

```bash
"$HOME/.local/bin/worktree-setup" "$T3CODE_WORKTREE_PATH"
```

Set `async` to `false` so T3 waits for the script before starting the first
agent turn. If setup fails, fix the error and run `worktree-setup .` from the
worktree root before resuming. This runs all steps again. Sending another
message in T3 can start an agent without retrying setup.

## Configure

Use one table per canonical `origin` remote. Repositories without a matching
table skip setup. Only configure repositories you trust. Install commands can
execute code from the new checkout.

```toml
[projects."github.com/membranehq/platform"]
fresh-base = true
copy = ["CLAUDE.local.md", ".env"]
steps = ["mise exec -- make setup"]
```

The CLI validates the selected table before running these operations in order.

1. With `fresh-base = true`, the CLI can reset an eligible clean branch to
   the fetched `origin/HEAD`. It skips the reset if you omit the branch name,
   specify a different branch, or have a detached HEAD.
2. `copy` lists relative paths to regular files in the primary checkout. The
   CLI skips missing sources and existing targets. It rejects symbolic links
   at the destination and in parent directories inside the new worktree.
3. `steps` lists non-empty shell commands. Each runs in a separate `/bin/sh`
   process in the worktree. For compatibility, commands receive
   `WORKTREE_SETUP_MAIN_REPO`, `WORKTREE_SETUP_PATH` and `WORKTREE_SETUP_BRANCH`. The branch variable
   is empty when you omit the second argument.

## Exit status and hooks

The CLI exits with 0 on success, 2 for incorrect arguments and 1 on setup
failure. For a selected table with a `steps` key, it also records progress
in the existing per-worktree marker. Find it from the checkout with:

```bash
git rev-parse --path-format=absolute --git-path worktree-setup
```

Each update atomically replaces the file with a single line:

- `running <pid> <start-unix-ms>` identifies the setup process. A dead PID
  means setup was interrupted.
- `done <exit-code> <end-unix-ms>` records 0 on success, the failing step's
  exit code, or 128 plus the signal number if a signal killed the step.
  Other failures during setup record 1.

A table with no `steps` key skips the marker even if it copies files.

## Development

```bash
npm ci
make lint
make test
```

The tests use real Git repositories and exercise the extracted release
archive without npm dependencies. The CLI uses a vendored Valibot ESM
bundle. See [vendor/valibot/UPSTREAM.md](vendor/valibot/UPSTREAM.md) for
the Bun version and instructions to rebuild the decoder.
