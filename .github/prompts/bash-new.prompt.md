---
mode: agent
tools: ['runCommands', 'runTasks', 'createFile', 'createDirectory', 'editFiles', 'search', 'todos', 'fetch', 'githubRepo']
description: 'Generate a DRY, reusable Bash script (with externalized config, strict mode, and helper libs) plus matching config and optional libs.'
---
# 🎯 Goal
Create a **production-grade Bash tool** that is clean, DRY, easy to debug, succinct, modular, small responsibility, and reusable. Output a ready-to-paste script for `bin/${input:scriptName:my-script}`, a matching `etc/${input:scriptName:my-script}.conf`, and (if needed) new `lib/*.sh` helpers.

Use the inputs below to specialize the script’s purpose, flags, defaults, and dependencies.

## 📥 Inputs
- **Task:** ${input:task:Describe what the script should do (one sentence).}
- **scriptName:** ${input:scriptName:my-script}
- **CLI flags & args:** ${input:cliFlags:"-u URL (required), -o OUTPUT (default=out.csv), -q (quiet), --dry-run"}
- **Config variables (name=default[type]):** ${input:configVars:"TIMEOUT=30[int], MODE=safe[enum:safe,fast], RETRIES=3[int], SLEEP=2[int]"}
- **Dependencies:** ${input:dependencies:"curl, jq"}
- **Examples (2+ commands):** ${input:examples:"./bin/my-script -u https://api.example.com -o results.csv\n./bin/my-script --dry-run -u https://api.example.com"}
- **Domain-specific exit codes (optional):** ${input:domainExitCodes:"11=API_ERROR,12=PARSE_ERROR"}

## 🧱 Project layout (assumed)
```

project/
bin/      # entrypoint scripts (thin)
lib/      # shared bash libraries
etc/      # default configs (checked-in)
env/      # local overrides (gitignored)
test/     # bats tests (optional)

````

## ✅ Hard requirements (follow exactly)
- Shebang & strict mode at top:
```bash
  #!/usr/bin/env bash
  set -Eeuo pipefail
  IFS=$'\n\t'
```

* **Sections:** metadata, libs, defaults, config, CLI parsing, traps, validation, main.
* **Thin entrypoint** with business logic in functions; `main "$@"` at end.
* **Externalized config**: load (if present) `../etc/${input:scriptName:my-script}.conf` then `../env/${input:scriptName:my-script}.local`.
  **Precedence:** CLI > env > local > default file > hardcoded fallback.
* **Flags:** implement `--help`, `--version`, and `--dry-run`.
* **Validation helpers:** `require_cmd`, `require_nonempty`, `require_int`, `retry`.
* **Quoting:** quote all variable expansions; use `[[ ... ]]`; prefer `printf` over `echo`.
* **Traps:** `trap 'on_error "${LINENO}" "${BASH_COMMAND}"' ERR` and `trap cleanup EXIT`.
* **Logging API:** `debug/info/warn/error/die` with ISO8601 UTC timestamps.
* **Idempotence** and optional **lockfile** to prevent concurrent runs.
* **Exit codes:** `0` success; `2` usage; `3` config; `4` dependency; plus domain-specific from inputs.
* Must be **shellcheck-clean** and **shfmt-formatted** (2 spaces, -ci, -sr).

'## 🧩 What to generate

1. **bin/${input:scriptName:my-script}** (full script, runnable)
2. **etc/${input:scriptName:my-script}.conf** (documented defaults)
3. **lib/logging.sh**, **lib/cli.sh**, and any additional libs only if they don't already exist (emit their content so I can add them)
4. **docs/${input:scriptName:my-script}.md** (detailed documentation for the specific script)

## 🧪 Tests & CI (include snippets)

* A minimal **bats** test for CLI parsing and one happy-path.
* A `Makefile` fragment with `lint`, `fmt`, `test` targets (no system install/uninstall - this is part of a larger project).

## 🧾 Output format (very important)

Return a **single Markdown response** with separate fenced blocks in this order:

1. `bin/${input:scriptName:my-script}` (bash)
2. `etc/${input:scriptName:my-script}.conf` (ini or bash-sourced)
3. Any new `lib/*.sh` (bash)
4. `test/${input:scriptName:my-script}.bats` (bash)
5. `docs/${input:scriptName:my-script}.md` (detailed documentation)
6. `Makefile` fragment (make) - no system install targets, component of larger project
7. Short **USAGE** section with examples from inputs

## 🛡️ Non-functional rules

* Never print secrets; redact if logging.
* Network calls behind `retry <attempts> <sleep> <cmd...>`.
* File writes are **atomic** (tmp file + `mv`).
* Prefer arrays for lists; use `mapfile -t`.
* Avoid UUOC and useless `cat`.
* Keep entrypoint under ~120 lines; move reusable logic to `lib/`.

## 🧠 Domain wiring

**Task details:** ${input:task}
**CLI:** ${input:cliFlags}
**Config vars:** ${input:configVars}
**Dependencies:** ${input:dependencies}
**Examples:**
${input:examples}

## 📦 Deliver now

Generate all files with complete content. If an input is missing, **choose sane defaults**—do not pause to ask questions. Then print a concise postscript reminding me to run `shellcheck`, `shfmt`, and `bats`.
