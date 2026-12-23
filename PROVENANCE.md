# Provenance — shx

What was his, and what the machine wrote.

## What was his

- **The bet.** "The fundamental problem with tools is that they are JSON-based. And command line is much more native and powerful for a model." He calls it a speculative bet: more tool schemas are not what makes an agent stronger.
- **The ceiling and the move-on.** In the same conversation he asked for a default timeout of 10–15 seconds, extendable per call, and for a long-running `find` to keep running in the background instead of blocking the call. That sentence is `TIME_LIMIT=15`, `--timeout N` and `--bg`.
- **The numbers.** The 131 tool definitions in 8 MCP families, 2,147 session logs, 102,997 tool calls, 30,646 bash calls, 1,355 of 30,500 timed bash calls past 15 s and 419 past a minute are counted from his company's tool registry and session logs.
- **Shipping it as a script with a skill.** The decision to publish the bet as one wrapper and one skill.

## What was machine

- **Every file in this repo.** `bin/shx`, `shx.conf`, `install.sh`, the skill, the README, the example, the issue form, this file. An AI assistant drafted them from his quoted sentence, his timeout ask, and the measured logs.
- **The skip-list** (`node_modules .git dist build .next target venv vendor`), the **200-line tail** and the `.shx/logs/` path. He asked for the ceiling; the skip-list and the tail are the wrapper's answer to the other two ways a shell floods a call. Eight directory names is a guess from one company's logs, not a measurement.
- **The one rule in the skill** ("one shell call beats a family of tools") and the name `shx`.
- **The sample repo in `examples/before-after.md`** — made for the probes, and small on purpose.

## Honest caveat

The bet is his and stays marked speculative. The receipts show that the shell is the most-called tool and that it has no defaults; they do not show that a wrapper makes an agent better. The durations are timestamp deltas between a tool call and its result in session logs, not instrumented timings, and 146 of the 30,646 bash calls had no matched result. The 131 registry tools include API families (`notion` 47, `playwright-mcp` 23) that a shell binary cannot replace.

Read and revise before treating any line here as his.
