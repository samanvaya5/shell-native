# shx

**Give the model a shell, not another schema. Then give the shell a time limit.**

`shx` is one bash script that runs any command with four defaults turned on: a 15 s ceiling, a skip-list, the last 200 lines, and a handle for work that runs longer.

## Install

```bash
git clone https://github.com/samanvaya5/shell-native.git && cd shell-native && ./install.sh
npx skills add samanvaya5/shell-native --skill shell
```

The first line puts `shx` in `~/.local/bin/shx` and its config in `~/.config/shx.conf` (an existing config is kept). The second is the skill, for agents that read skills.

## Try it in 5 minutes

```bash
shx --help
shx find . -name '*.ts'       # skips node_modules, .git, dist, build, .next, target, venv, vendor
shx sleep 30                  # back in ~15 s, exit 124, partial output kept
shx --bg make test            # returns a pid and a log path; read the log when you want
shx seq 1 5000                # prints the last 200 lines and the path to all 5,000
```

Point your agent at the skill: every command goes through `shx`. Measured probes: [examples/before-after.md](examples/before-after.md).

## The counts

From 2,147 session logs and the tool registry of the codebase this came from:

- **131** JSON tool definitions in **8** MCP families — notion 47, github 26, playwright-mcp 23, subtext 14, stitch 7, typescript-mcp 7, twitter 5, context7 2
- **102,997** tool calls; **bash: 30,646** of them (29.8%) — the most-called tool by a third
- **1,355 of 30,500** timed bash calls ran past 15 s; **419** past a minute
- `find`: 1,930 timed calls, median 1.5 s, 229 past 15 s, 68 past a minute

The shell has no defaults. The three ways a call floods — the walk through `node_modules`, the call that never returns, the 50,000-line dump — are what the 131 schemas grew around.

## The four defaults

| # | default | what it does | change it |
|---|---|---|---|
| 1 | ceiling | 15 s, then kills the process tree, prints exit 124 and keeps what was printed | `--timeout 60` for one call, `SHX_TIMEOUT=60`, `TIME_LIMIT=` in `shx.conf` (0 = none) |
| 2 | skip-list | `find`, `rg`, `grep` get `node_modules .git dist build .next target venv vendor` pruned or excluded | `SKIP=` in `shx.conf` |
| 3 | tail | the last 200 lines shown; the full output at `.shx/logs/<timestamp>.log`, path printed | `KEEP_LINES=` in `shx.conf` |
| 4 | handle | `--bg` detaches the command, prints its pid and log path, returns at once | — |

`shx` prints exit code and elapsed seconds on the first line, then the tail. It exits with the command's own code (124 on a timeout), so the harness still sees the failure.

## What's missing

- **File and repo work only.** The biggest registry families, notion 47 and playwright-mcp 23, are API calls a shell binary cannot replace.
- **A command run around `shx` bypasses it.** The wrapper cannot intercept a shell call that never goes through it.
- **The durations are timestamp deltas** between a tool call and its result in session logs, not instrumented timings. 30,500 of 30,646 bash calls had a matched result.
- **The skip-list is eight names read off one company's logs.** Your slow folder may not be in it; edit `shx.conf`.
- **Tested on macOS (bash 3.2) only;** Linux is untested.

Ran it? [Tell the author where it hung](https://github.com/samanvaya5/shell-native/issues/new?template=did-it-hang.yml), or where it never did.

## Who made this

Samanvay — [X: @SamanvayaY](https://x.com/SamanvayaY).

## Where this came from

> "The fundamental problem with tools is that they are JSON-based. And command line is much more native and powerful for a model."

In the same conversation he asked for the ceiling: a default of 10–15 seconds, extendable per call, and a running command that moves on instead of blocking the call. `shx` is that as a script. The ceiling and `--bg` are his; the skip-list and the 200-line tail are the wrapper's answers to the other two ways a shell floods a call. He calls the bet speculative. See [PROVENANCE.md](PROVENANCE.md) for what is his and what the machine wrote.

## License

[MIT](LICENSE).
