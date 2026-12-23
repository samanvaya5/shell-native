# Before / after — the probes, measured

Run on a scratch repo of **13 files in 11 folders**, eight of the folders named in the skip-list:

```
app/.git/config                     app/.next/x.js       app/build/out.js
app/dist/out.js                     app/node_modules/leftpad/index.js
app/node_modules/leftpad/package.json
app/target/x.js                     app/vendor/x.js      app/venv/x.js
app/src/main.js                     app/src/app.sql      app/src/readme.md
app/top.sql
```

`shx` was the repo copy, `bin/shx`, called from the folder that contains `app/`. In the transcript below the log directory is shortened to `/scratch/.shx/logs/<ts>.log` (the real output carried the full path) and the timestamp is `<ts>`; every other line is captured output.

## 1 · find: the skip-list

```
$ find app -name '*.js' | wc -l
       8
$ find app -name '*.js'
app/.next/x.js
app/build/out.js
app/dist/out.js
app/node_modules/leftpad/index.js
app/src/main.js
app/target/x.js
app/vendor/x.js
app/venv/x.js

$ shx find app -name '*.js'
[shx] exit 0 · 0.2s · log /scratch/.shx/logs/<ts>.log
app/src/main.js
```

Eight js files, seven of them under a skipped folder. `shx` prints the one that is left; the log holds everything.

## 2 · grep and rg

```
$ grep -rn hello app | wc -l
       9
$ shx grep -rn hello app
[shx] exit 0 · 0.2s · log /scratch/.shx/logs/<ts>.log
app/src/readme.md:3:hello from markdown
app/src/main.js:1:console.log('hello from src');

$ shx rg -n hello app
[shx] exit 0 · 0.2s · log /scratch/.shx/logs/<ts>.log
app/src/main.js:1:console.log('hello from src');
app/src/readme.md:3:hello from markdown
```

`grep` gets `--exclude-dir=<dir>` per skipped folder; `rg` gets `--glob '!<dir>' --glob '!<dir>/**'`. Nine hits raw, two through `shx`.

## 3 · the 15 s ceiling

```
$ time sleep 30
real	0m30.014s

$ shx sleep 30
[shx] timeout 15s · exit 124 · 15.3s · log /scratch/.shx/logs/<ts>.log
[shx] cut at 15s; partial output below. --timeout N for one call, or --bg to detach.
[shx] (no output)
$ echo $?
124
```

The command is TERM'd at the ceiling (polled every 0.1 s, process tree collected with `pgrep -P`), the elapsed is wall time, the exit code is 124. The overrides, measured:

```
$ shx --timeout 2 sleep 10
[shx] timeout 2s · exit 124 · 2.3s · log /scratch/.shx/logs/<ts>.log

$ SHX_TIMEOUT=3 shx sleep 10
[shx] timeout 3s · exit 124 · 3.3s · log /scratch/.shx/logs/<ts>.log

$ shx --timeout 0 sleep 1
[shx] exit 0 · 1.0s · log /scratch/.shx/logs/<ts>.log
```

What was printed before the cut is kept:

```
$ shx --timeout 2 'while true; do echo tick; sleep 0.5; done'
[shx] timeout 2s · exit 124 · 2.2s · log /scratch/.shx/logs/<ts>.log
[shx] cut at 2s; partial output below. --timeout N for one call, or --bg to detach.
tick
tick
tick
tick
```

## 4 · --bg, the handle

```
$ shx --bg 'sleep 3; echo done from bg; uname -s'
[shx] bg pid=4928 log=/scratch/.shx/logs/<ts>.log
       running? kill -0 4928   read: tail -n 20 /scratch/.shx/logs/<ts>.log   stop: kill 4928

$ ps -p 4928 -o pid=,ppid=,command=
 4928     1 /bin/bash -c sleep 3; echo done from bg; uname -s

# 4 s later
$ cat /scratch/.shx/logs/<ts>.log
done from bg
Darwin
$ kill -0 4928 2>/dev/null && echo running || echo gone
gone
```

The call returns at once with a pid and a log path; the job is reparented to 1 (detached), the log file exists empty from the start, and holds the output when the job ends. A plain `shx --bg sleep 10` gave the same shape: `ps` right after read `4844 00:00 sleep 10`, the log was 0 bytes, the pid was gone after 11 s.

## 5 · long output

```
$ seq 1 5000 | wc -l
    5000

$ shx seq 1 5000
[shx] exit 0 · 0.2s · log /scratch/.shx/logs/<ts>.log
--- last 200 of 5000 lines ---
4801
...
5000

$ wc -l /scratch/.shx/logs/<ts>.log
    5000 /scratch/.shx/logs/<ts>.log
$ wc -c /scratch/.shx/logs/<ts>.log
   23893 /scratch/.shx/logs/<ts>.log
```

The command printed 5,000 lines. `shx` printed 202 lines of its own — the header line, the cut line, the last 200 (4801–5000) — and the path to all 5,000.

## 6 · exit codes pass through

```
$ shx false
[shx] exit 1 · 0.1s · log /scratch/.shx/logs/<ts>.log
[shx] (no output)
$ echo $?
1
$ shx sh -c 'exit 7'
[shx] exit 7 · 0.1s · log /scratch/.shx/logs/<ts>.log
$ echo $?
7
$ shx nosuchcmd_xyz
[shx] exit 127 · 0.2s · log /scratch/.shx/logs/<ts>.log
/…/bin/shx: line 198: nosuchcmd_xyz: command not found
$ echo $?
127
```

## 7 · shx --help

```
shx 0.1 — the shell with defaults.

  shx [--timeout N] [--bg] <command...>

  15s ceiling; last 200 lines shown; whole output in .shx/logs/<timestamp>.log;
  exit code, seconds and that path printed. find, rg and grep get the skip-list.

recipes
  git      shx git log --oneline -20
  gh       shx gh issue list --state open --limit 20
  rg       shx rg -n 'TODO' --type ts
  find     shx find . -name '*.sql' -newer package.json
  sqlite3  shx sqlite3 -readonly app.db '.tables'
  curl     shx curl -fsSL https://api.github.com/repos/samanvaya5/shell-native

  --timeout N, -t N   ceiling in seconds (0 = none)
  --bg                detach; prints pid + log path, returns at once
  shx 'git diff | head -40'    one quoted line runs through bash
  config: $SHX_CONF > shx.conf next to shx > ~/.config/shx.conf; SHX_TIMEOUT overrides
```

## Rerunning the probes

```bash
mkdir -p app/node_modules/leftpad app/src app/dist app/build app/.next app/target app/venv app/vendor app/.git
printf "console.log('hello from node_modules');\n" > app/node_modules/leftpad/index.js
printf '{}\n' > app/node_modules/leftpad/package.json
printf "console.log('hello from src');\n" > app/src/main.js
printf '# app\n\nhello from markdown\n' > app/src/readme.md
printf 'select 1;\n' > app/src/app.sql
printf 'select 2;\n' > app/top.sql
printf "console.log('hello from dist');\n" > app/dist/out.js
printf "console.log('hello from build');\n" > app/build/out.js
for d in target venv vendor .next; do printf "console.log('hello from %s');\n" "$d" > "app/$d/x.js"; done
printf '[core]\n\trepositoryformatversion = 0\n' > app/.git/config
```

Then run the `shx` lines above from the folder that contains `app/`.
