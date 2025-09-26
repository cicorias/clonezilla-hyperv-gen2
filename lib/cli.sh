#!/usr/bin/env bash
# =============================================================================
# cli.sh - CLI utilities for Bash scripts  
# =============================================================================
# Provides command-line interface utilities and helper functions
# Functions: show_version, show_help, parse_common_args, validate_args
# =============================================================================

# Show version information
show_version() {
  local script_name="${1}"
  local version="${2}"
  printf '%s version %s\n' "${script_name}" "${version}"
}

# Confirm user action (y/N)
confirm() {
  local message="${1}"
  local response
  
  printf '%s [y/N]: ' "${message}"
  read -r response
  
  case "${response,,}" in  # Convert to lowercase
    y|yes)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Ask user for input with default value
ask() {
  local prompt="${1}"
  local default="${2:-}"
  local response
  
  if [[ -n "${default}" ]]; then
    printf '%s [%s]: ' "${prompt}" "${default}"
  else
    printf '%s: ' "${prompt}"
  fi
  
  read -r response
  
  if [[ -z "${response}" && -n "${default}" ]]; then
    printf '%s\n' "${default}"
  else
    printf '%s\n' "${response}"
  fi
}

# Validate that a file exists and is readable
validate_file() {
  local file_path="${1}"
  local file_desc="${2:-file}"
  
  if [[ ! -f "${file_path}" ]]; then
    die "Required ${file_desc} not found: ${file_path}" 3
  fi
  
  if [[ ! -r "${file_path}" ]]; then
    die "Required ${file_desc} is not readable: ${file_path}" 3
  fi
}

# Validate that a directory exists and is writable
validate_dir() {
  local dir_path="${1}"
  local dir_desc="${2:-directory}"
  local create="${3:-false}"
  
  if [[ ! -d "${dir_path}" ]]; then
    if [[ "${create}" == "true" ]]; then
      mkdir -p "${dir_path}" || die "Cannot create ${dir_desc}: ${dir_path}" 3
    else
      die "Required ${dir_desc} not found: ${dir_path}" 3
    fi
  fi
  
  if [[ ! -w "${dir_path}" ]]; then
    die "Required ${dir_desc} is not writable: ${dir_path}" 3
  fi
}

# Check if running as root
require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    die "This script must be run as root" 4
  fi
}

# Check if NOT running as root
require_non_root() {
  if [[ "${EUID}" -eq 0 ]]; then
    die "This script should not be run as root" 4
  fi
}

# Parse common command-line flags
# Returns: 0 if flag was handled, 1 if not recognized
parse_common_flag() {
  local flag="${1}"
  shift
  
  case "${flag}" in
    -q|--quiet)
      QUIET=true
      set_quiet true
      return 0
      ;;
    -v|--verbose)
      set_log_level debug
      return 0
      ;;
    --dry-run)
      DRY_RUN=true
      info "Dry run mode enabled"
      return 0
      ;;
    -h|--help)
      show_usage
      exit 0
      ;;
    --version)
      show_version "${SCRIPT_NAME:-script}" "${VERSION:-1.0.0}"
      exit 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Print a horizontal separator line
separator() {
  local char="${1:--}"
  local width="${2:-80}"
  
  printf '%*s\n' "${width}" | tr ' ' "${char}"
}

# Print a centered header
header() {
  local text="${1}"
  local width="${2:-80}"
  local padding=$(( (width - ${#text}) / 2 ))
  
  separator "=" "${width}"
  printf '%*s%s\n' "${padding}" "" "${text}"
  separator "=" "${width}"
}

# Progress indicator for long-running operations
progress() {
  local current="${1}"
  local total="${2}"
  local message="${3:-Processing}"
  local width=50
  
  local percent=$(( current * 100 / total ))
  local filled=$(( current * width / total ))
  local empty=$(( width - filled ))
  
  printf '\r%s [' "${message}"
  printf '%*s' "${filled}" | tr ' ' '#'
  printf '%*s' "${empty}" | tr ' ' '-'
  printf '] %d%% (%d/%d)' "${percent}" "${current}" "${total}"
  
  if [[ "${current}" -eq "${total}" ]]; then
    printf '\n'
  fi
}

# Spinner for indefinite operations
spinner() {
  local pid="${1}"
  local message="${2:-Working}"
  local delay=0.1
  local spin_chars='|/-\'
  
  printf '%s ' "${message}"
  
  while kill -0 "${pid}" 2>/dev/null; do
    for char in $(echo "${spin_chars}" | fold -w1); do
      printf '\b%s' "${char}"
      sleep "${delay}"
      if ! kill -0 "${pid}" 2>/dev/null; then
        break 2
      fi
    done
  done
  
  printf '\b \n'
}