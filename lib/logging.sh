#!/usr/bin/env bash
# =============================================================================
# logging.sh - Logging utilities for Bash scripts
# =============================================================================
# Provides standardized logging functions with ISO8601 UTC timestamps
# Functions: debug, info, warn, error, die
# =============================================================================

# Check if QUIET is set, default to false
QUIET="${QUIET:-false}"

# Logging levels
readonly LOG_DEBUG=0
readonly LOG_INFO=1  
readonly LOG_WARN=2
readonly LOG_ERROR=3

# Current log level (can be overridden by LOG_LEVEL env var)
LOG_LEVEL="${LOG_LEVEL:-${LOG_INFO}}"

# Get current UTC timestamp in ISO8601 format
timestamp() {
  date -u '+%Y-%m-%dT%H:%M:%S.%3NZ'
}

# Internal logging function
_log() {
  local level="${1}"
  local level_name="${2}"
  local message="${3}"
  
  # Check if we should log this level
  if [[ "${level}" -lt "${LOG_LEVEL}" ]]; then
    return 0
  fi
  
  # Check if quiet mode is enabled (but always show errors)
  if [[ "${QUIET}" == "true" && "${level}" -lt "${LOG_ERROR}" ]]; then
    return 0
  fi
  
  local ts
  ts=$(timestamp)
  
  # Use appropriate output stream
  if [[ "${level}" -ge "${LOG_ERROR}" ]]; then
    printf '[%s] %s: %s\n' "${ts}" "${level_name}" "${message}" >&2
  else
    printf '[%s] %s: %s\n' "${ts}" "${level_name}" "${message}"
  fi
}

# Debug logging (level 0)
debug() {
  local message="${1}"
  _log "${LOG_DEBUG}" "DEBUG" "${message}"
}

# Info logging (level 1)  
info() {
  local message="${1}"
  _log "${LOG_INFO}" "INFO" "${message}"
}

# Warning logging (level 2)
warn() {
  local message="${1}" 
  _log "${LOG_WARN}" "WARN" "${message}"
}

# Error logging (level 3)
error() {
  local message="${1}"
  _log "${LOG_ERROR}" "ERROR" "${message}"
}

# Error logging with exit
die() {
  local message="${1}"
  local exit_code="${2:-1}"
  
  error "${message}"
  exit "${exit_code}"
}

# Set log level by name
set_log_level() {
  local level_name="${1^^}"  # Convert to uppercase
  
  case "${level_name}" in
    DEBUG)
      LOG_LEVEL="${LOG_DEBUG}"
      ;;
    INFO)
      LOG_LEVEL="${LOG_INFO}"
      ;;
    WARN|WARNING)
      LOG_LEVEL="${LOG_WARN}"
      ;;
    ERROR)
      LOG_LEVEL="${LOG_ERROR}"
      ;;
    *)
      error "Invalid log level: ${level_name}"
      return 1
      ;;
  esac
  
  debug "Log level set to: ${level_name}"
}

# Enable/disable quiet mode
set_quiet() {
  local quiet="${1:-true}"
  QUIET="${quiet}"
  debug "Quiet mode: ${QUIET}"
}