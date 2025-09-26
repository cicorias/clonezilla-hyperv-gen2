---
applyTo: '**/*.sh'
---

# Bash scripting guidelines (LLM-ready)

## 1) Core principles

* **Prefer POSIX where possible, Bash when needed.** If using Bash features, declare `#!/usr/bin/env bash`.
* **Fail fast & loudly.** Use strict modes and consistent error handling.
* **DRY everything.** Factor common logic into functions and shared libraries.
* **Externalize configuration.** Keep all mutable data outside scripts; support layered config.
* **Make scripts idempotent.** Repeatable runs shouldn't break things.
* **Be explicit.** Quote variables, check exits, validate inputs.

---

## 2) Project layout (promote reuse)

```
project/
  bin/             # entrypoint scripts (thin)
    do-thing
  lib/             # shared bash libraries
    logging.sh
    fs.sh
    net.sh
    cli.sh
  etc/             # default configs (checked-in)
    do-thing.conf
  env/             # environment-specific overrides (ignored by VCS)
    do-thing.local
  scripts/         # one-off tooling
  test/            # bats/shunit tests
```

**Rules**

* `bin/*` should be short "orchestrators" that call functions in `lib/*`.
* Config precedence: **CLI flags > env vars > local file > default file**.

---

## 3) Minimal script template (tight + safe)

```bash
#!/usr/bin/env bash
# shellcheck disable=SC2155
set -Eeuo pipefail
IFS=$'\n\t'

# --- metadata ---
readonly SCRIPT_NAME=${0##*/}
readonly SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# --- libs ---
# Always reference via SCRIPT_DIR to avoid $PATH surprises.
source "${SCRIPT_DIR}/../lib/logging.sh"
source "${SCRIPT_DIR}/../lib/cli.sh"

# --- defaults ---
: "${MODE:=safe}"          # env or config fallback
: "${TIMEOUT:=30}"

# --- config loading (layered) ---
DEFAULT_CFG="${SCRIPT_DIR}/../etc/do-thing.conf"
LOCAL_CFG="${SCRIPT_DIR}/../env/do-thing.local"
[[ -f "$DEFAULT_CFG" ]] && source "$DEFAULT_CFG"
[[ -f "$LOCAL_CFG"   ]] && source "$LOCAL_CFG"

# --- CLI parsing (getopts or lib/cli.sh) ---
# Example: -m MODE -t TIMEOUT -q (quiet)
MODE="$MODE" TIMEOUT="$TIMEOUT" QUIET=false
parse_cli "$@"  # should set MODE, TIMEOUT, QUIET

# --- traps ---
cleanup() { debug "cleanup"; }
on_error() { error "failed at line $1: $2"; }
trap 'on_error "${LINENO}" "${BASH_COMMAND}"' ERR
trap cleanup EXIT

# --- validation ---
require_nonempty "MODE" "$MODE"
require_int      "TIMEOUT" "$TIMEOUT"

main() {
  info "starting ${SCRIPT_NAME} (mode=${MODE}, timeout=${TIMEOUT})"
  # ... your logic here (call lib functions) ...
}

main "$@"
```

---

## 4) Reusable utilities (example `lib/` functions)

### `lib/logging.sh`

```bash
#!/usr/bin/env bash
set -Eeuo pipefail

_ts() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }

_log() { printf '%s [%s] %s\n' "$(_ts)" "$1" "$2" >&2; }
debug() { [[ "${DEBUG:-0}" == "1" ]] && _log "DEBUG" "$*"; }
info()  { _log "INFO"  "$*"; }
warn()  { _log "WARN"  "$*"; }
error() { _log "ERROR" "$*"; }

die()   { error "$*"; exit 1; }

require_cmd()     { command -v "$1" >/dev/null || die "missing command: $1"; }
require_nonempty(){ [[ -n "$2" ]] || die "$1 is empty"; }
require_int()     { [[ "$2" =~ ^[0-9]+$ ]] || die "$1 must be integer"; }

retry() { # retry <attempts> <sleep> <cmd...>
  local attempts="$1" sleep_s="$2"; shift 2
  local i
  for ((i=1; i<=attempts; i++)); do
    if "$@"; then return 0; fi
    [[ $i -lt $attempts ]] && sleep "$sleep_s"
  done
  return 1
}
```

### `lib/cli.sh` (simple, composable)

```bash
#!/usr/bin/env bash
set -Eeuo pipefail

parse_cli() {
  while getopts ":m:t:q" opt; do
    case $opt in
      m) MODE="$OPTARG" ;;
      t) TIMEOUT="$OPTARG" ;;
      q) QUIET=true ; DEBUG=0 ;;
      \?) echo "Unknown option -$OPTARG" >&2; exit 2 ;;
      :)  echo "Option -$OPTARG requires an argument" >&2; exit 2 ;;
    esac
  done
  shift $((OPTIND-1))
}
```

---

## 5) Configuration & variable externalization

* **Use layered sources** (in order): CLI → env → `env/*.local` → `etc/*.conf` → hardcoded defaults.
* **Document all variables** (name, type, default, allowed values) in `etc/README.md`.
* Prefer **UPPER_SNAKE_CASE** for config vars, **lower_snake_case** for locals.
* Use **parameter expansion defaults** safely:

  * Read with default (doesn't mutate): `foo="${FOO:-default}"`
  * Set if unset/null: `: "${FOO:=default}"` (mutates environment for downstream calls)
* Keep secrets out of repos. Support `.env` (dotenv) files, but **never echo secrets** in logs.

---

## 6) DRY techniques that scale

* **Library-first:** any logic used twice → move to `lib/*.sh`.
* **Thin entrypoints:** `bin/*` should just parse CLI, call `lib` functions.
* **Common patterns as helpers:** `retry`, `with_lock`, `with_tmpdir`, `json_get`, `csv_read`, `safe_rm`.
* **Template + Make target:** `make scaffold name=foo` copies the template into `bin/foo` + `etc/foo.conf`.

Example `with_tmpdir`:

```bash
with_tmpdir() {
  local d; d="$(mktemp -d)"; trap 'rm -rf -- "$d"' RETURN
  ( cd "$d" && "$@" )
}
```

---

## 7) Error handling & safety

* Start scripts with: `set -Eeuo pipefail` and `IFS=$'\n\t'`.
* Always **quote expansions**: `"$var"` except when intentionally relying on word-splitting.
* Use **`[[` tests** over `[`.
* Prefer `printf` over `echo`.
* Validate inputs early; check exit codes of external tools.
* Use `trap` for `ERR` and `EXIT` to centralize cleanup/logging.
* For concurrency, implement a **lockfile** pattern to avoid duplicate runs.

Lock example:

```bash
with_lock() {
  local lock="/tmp/${SCRIPT_NAME}.lock"
  exec 9>"$lock"
  flock -n 9 || die "another instance is running"
  "$@"
}
```

---

## 8) CLI design (discoverable, scriptable)

* Implement `-h|--help` and `--version`.
* Support **dry-run** mode via `DRY_RUN=1` or `--dry-run`.
* **Exit codes**: 0 success, 2 usage error, 3 config error, 4 dependency missing, >10 domain-specific.
* Print machine-readable outputs when needed (JSON → `jq`, lines, TSV).

---

## 9) Performance & portability

* Use built-ins first; avoid UUOC & useless `cat`.
* Prefer **arrays** for lists; avoid word-splitting bugs.
* Use `mapfile -t arr < <(command)` to read lines robustly.
* When looping files: `shopt -s nullglob dotglob` as needed; avoid `ls | while read` pitfalls.

---

## 10) Testing, linting, formatting

* **Lint:** `shellcheck` (mandatory in CI).
* **Format:** `shfmt -i 2 -ci -sr`.
* **Test:** `bats` or `shunit2` with fixtures and golden files.
* Provide a `Makefile`:

```make
lint: ; shellcheck bin/* lib/*.sh
fmt:  ; shfmt -w bin lib
test: ; bats test
```

---

## 11) Patterns for external tools & I/O

* Check deps at start: `require_cmd curl jq awk`.
* Network ops: wrap in `retry 5 2 curl ...`.
* JSON: pipe through `jq -e` and check status.
* Files: write atomically via temp + `mv`.
* Logging: `info` for high-level steps, `debug` for fine detail, `error` for failures.

---

## 12) "Spec" the LLM: prompt contract

When you ask an LLM to generate Bash, give it an explicit contract. Example:

**System / Instructions**

* Use `#!/usr/bin/env bash`, `set -Eeuo pipefail`, `IFS=$'\n\t'`.
* Place business logic in functions; keep the entrypoint small.
* Load shared libs from `../lib/…` and configs from `../etc/…` and `../env/…`.
* Implement `parse_cli` with `getopts` supporting `-m`, `-t`, `-q`, `-h`.
* Provide `--dry-run` support (no side effects, only logs).
* All variables must be quoted; use `[[ … ]]` tests; use `printf` not `echo`.
* Output must pass `shellcheck` (no warnings) and be formatted by `shfmt`.
* Add `retry`, `require_cmd`, and `with_tmpdir` helpers (or import from `lib`).
* The script must be **idempotent** and **exit with meaningful codes**.

**Inputs to provide the LLM**

* A short **task description** and **I/O contract** (inputs, outputs, side effects).
* Required **dependencies** (`curl`, `jq`, …).
* **Config variables** with defaults and allowed values.
* Example **commands** and expected **logs** (debug vs info).
* The **directory layout** and import paths.

**Expected outputs from the LLM**

* `bin/<script>` (thin), `etc/<script>.conf` (defaults), optionally new `lib` funcs.
* A short **README** block at the top of the script with usage + examples.

---

## 13) Tiny, idiomatic examples

**Parameter defaults & validation**

```bash
: "${RETRIES:=3}"
: "${SLEEP:=2}"
require_int "RETRIES" "$RETRIES"
```

**Array-safe loops**

```bash
mapfile -t files < <(find "$ROOT" -type f -name '*.txt' -print0 | xargs -0 -n1 printf '%s\n')
for f in "${files[@]}"; do
  printf 'processing %s\n' "$f"
done
```

**Dry-run wrapper**

```bash
run() { if [[ "${DRY_RUN:-0}" == "1" ]]; then printf '[DRY] %q\n' "$*"; else "$@"; fi; }
```

---

## 14) Definition of Done (quality gate)

* `shellcheck` clean, `shfmt` formatted.
* `--help` prints usage and examples.
* Config precedence works; dry-run works.
* Idempotent rerun doesn't error; lock prevents concurrency hazards.
* Unit tests for at least parsing & critical paths.
