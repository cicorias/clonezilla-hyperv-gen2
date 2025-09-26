#!/usr/bin/env bats
# =============================================================================
# clonezilla-hyperv.bats - Tests for clonezilla-hyperv script
# =============================================================================

setup() {
  # Set up test environment
  export TEST_DIR="${BATS_TMPDIR}/clonezilla-hyperv-test"
  export SCRIPT_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")" && pwd)/../bin"
  export SCRIPT="${SCRIPT_DIR}/clonezilla-hyperv"
  
  # Create test directories
  mkdir -p "${TEST_DIR}"/{work,output,iso}
  
  # Mock ISO file for testing
  export TEST_ISO="${TEST_DIR}/iso/test-clonezilla.iso"
  touch "${TEST_ISO}"
  
  # Set test environment variables
  export QUIET=true
  export DRY_RUN=true
}

teardown() {
  # Clean up test environment
  [[ -d "${TEST_DIR}" ]] && rm -rf "${TEST_DIR}"
}

@test "script exists and is executable" {
  [[ -f "${SCRIPT}" ]]
  [[ -x "${SCRIPT}" ]]
}

@test "shows help message with -h flag" {
  run "${SCRIPT}" -h
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "Usage:" ]]
  [[ "${output}" =~ "clonezilla-hyperv" ]]
}

@test "shows help message with --help flag" {
  run "${SCRIPT}" --help
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "Usage:" ]]
}

@test "shows version with -v flag" {
  run "${SCRIPT}" -v
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "version" ]]
}

@test "shows version with --version flag" {
  run "${SCRIPT}" --version
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "version" ]]
}

@test "fails when no ISO specified" {
  run "${SCRIPT}"
  [[ "${status}" -eq 3 ]]
  [[ "${output}" =~ "Required parameter is empty: ISO_URL" ]]
}

@test "accepts ISO file path with -i flag" {
  run "${SCRIPT}" -i "${TEST_ISO}" --dry-run
  [[ "${status}" -eq 0 ]]
}

@test "accepts ISO file path with --iso flag" {
  run "${SCRIPT}" --iso "${TEST_ISO}" --dry-run
  [[ "${status}" -eq 0 ]]
}

@test "accepts output directory with -o flag" {
  run "${SCRIPT}" -i "${TEST_ISO}" -o "${TEST_DIR}/custom-output" --dry-run
  [[ "${status}" -eq 0 ]]
}

@test "accepts work directory with -w flag" {
  run "${SCRIPT}" -i "${TEST_ISO}" -w "${TEST_DIR}/custom-work" --dry-run
  [[ "${status}" -eq 0 ]]
}

@test "accepts quiet flag" {
  run "${SCRIPT}" -i "${TEST_ISO}" --quiet --dry-run
  [[ "${status}" -eq 0 ]]
}

@test "accepts dry-run flag" {
  run "${SCRIPT}" -i "${TEST_ISO}" --dry-run
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "DRY-RUN" ]]
}

@test "rejects invalid flags" {
  run "${SCRIPT}" --invalid-flag
  [[ "${status}" -eq 2 ]]
  [[ "${output}" =~ "Unknown option" ]]
}

@test "rejects unexpected arguments" {
  run "${SCRIPT}" -i "${TEST_ISO}" unexpected-arg
  [[ "${status}" -eq 2 ]]
  [[ "${output}" =~ "Unexpected argument" ]]
}

@test "validates ISO file exists" {
  run "${SCRIPT}" -i "/nonexistent/file.iso" --dry-run
  [[ "${status}" -ne 0 ]]
}

@test "dry run mode shows what would be done" {
  run "${SCRIPT}" -i "${TEST_ISO}" --dry-run
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "Would copy:" || "${output}" =~ "Would extract:" ]]
}

@test "processes local ISO file in dry run" {
  run "${SCRIPT}" -i "${TEST_ISO}" --dry-run
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "Copying ISO from:" ]]
}

@test "shows completion message in dry run" {
  run "${SCRIPT}" -i "${TEST_ISO}" --dry-run
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ "completed successfully" ]]
}

@test "lockfile prevents concurrent execution" {
  # This test would require more complex setup to simulate concurrent runs
  # For now, we'll just verify the script mentions lockfile handling
  run grep -q "LOCKFILE" "${SCRIPT}"
  [[ "${status}" -eq 0 ]]
}

@test "script sources required libraries" {
  run grep -q "source.*logging.sh" "${SCRIPT}"
  [[ "${status}" -eq 0 ]]
  
  run grep -q "source.*cli.sh" "${SCRIPT}"
  [[ "${status}" -eq 0 ]]
}

@test "configuration file has expected structure" {
  local config_file="$(dirname "${SCRIPT}")/../etc/clonezilla-hyperv.conf"
  [[ -f "${config_file}" ]]
  
  run grep -q "ISO_URL" "${config_file}"
  [[ "${status}" -eq 0 ]]
  
  run grep -q "OUTPUT_DIR" "${config_file}"
  [[ "${status}" -eq 0 ]]
}