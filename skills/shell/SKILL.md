---
name: shell
description: Run every command through shx — a 15s ceiling, a skip-list, a 200-line tail with a log path, and a background handle.
---

# shell

A shell call should come back. `shx` is bash with four defaults: it stops a command at 15 s, prunes the dependency folders for `find`/`rg`/`grep`, shows the last 200 lines and keeps the rest in `.shx/logs/`, and detaches a long job into a handle you can check.

## When to use

- Any command is about to be run: `git`, `gh`, `rg`, `find`, `grep`, `sqlite3`, `curl`, `npm`, `make`, a test, a build.
- A `find` or `grep` in a repo with `node_modules` or `.git`.
- A command that may run past 15 s, or print a lot.

## Install

- Agent that reads skills: `npx skills add samanvaya5/shell-native --skill shell`
- Script: `git clone https://github.com/samanvaya5/shell-native && cd shell-native && ./install.sh` puts `shx` in `~/.local/bin/shx`.

## The loop

1. Read `shx --help` once. Six recipes — git, gh, rg, find, sqlite3, curl — not a schema.
2. Run `shx <command> [args…]`. Arguments pass through unchanged; one quoted line with a pipe runs through bash: `shx 'git diff | head -40'`.
3. Read the first line: exit code, elapsed seconds, log path. Then the tail, at most the last 200 lines. Exit 124 means the ceiling cut it.
4. On a timeout: if the tail shows progress, start it detached with `shx --bg <command>`. That returns a pid and a log path at once; check `tail -n 20 <log>` or `kill -0 <pid>`. For one call that needs longer, use `--timeout 60`.
5. On a non-zero exit that is not 124: read the tail before retrying. The error is in there.
6. If the tail is not enough, open the log path from the first line. Do not re-run the command to see the output again.

## The one rule

**One shell call beats a family of tools.** A `find`, a `grep`, a `sqlite3` query, a `curl` and a `git log` are five shell calls, not five tool families with five schemas. Reach for `shx` first; use a JSON tool only for what a shell binary cannot do.

## What not to do

- Do not pipe `shx` through `head` or `tail`; the pipe hides the exit code and `shx` already tails.
- Do not run `find` or `grep` raw; the skip-list is the point.
- Do not treat exit 124 as a command failure; it is the ceiling. Use `--bg` or `--timeout`.
- Do not re-run a cut command for its output; open the log path.
- Do not work around the wrapper in the command; edit `shx.conf` once.

Measured probes: `examples/before-after.md` in the repo.
