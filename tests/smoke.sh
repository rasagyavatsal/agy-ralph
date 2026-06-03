#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RALPH_BIN="${ROOT_DIR}/agy-ralph"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/agy-ralph-tests.XXXXXX")"

trap 'rm -rf "$TMP_ROOT"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_eq() {
  local expected="$1"
  local actual="$2"
  local message="$3"

  [[ "$expected" == "$actual" ]] || fail "${message}: expected '${expected}', got '${actual}'"
}

assert_contains() {
  local file="$1"
  local needle="$2"
  local message="$3"

  grep -Fq -- "$needle" "$file" || fail "${message}: ${file} does not contain ${needle}"
}

assert_not_contains() {
  local file="$1"
  local needle="$2"
  local message="$3"

  if grep -Fq -- "$needle" "$file"; then
    fail "${message}: ${file} unexpectedly contains ${needle}"
  fi
}

write_prompt() {
  local file="$1"
  cat > "$file" <<'EOF'
# Ralph Task

Make the test fake complete when appropriate.
EOF
}

run_basic_completion() {
  local dir="$TMP_ROOT/basic"
  local fake="$dir/fake-agy"
  local prompt="$dir/PROMPT.md"
  local args_file="$dir/args.txt"
  local out="$dir/stdout.txt"
  local err="$dir/stderr.txt"
  local status

  mkdir -p "$dir"
  write_prompt "$prompt"
  cat > "$fake" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$FAKE_ARGS_FILE"
echo "assistant output"
echo "<promise>COMPLETE</promise>"
EOF
  chmod +x "$fake"

  set +e
  FAKE_ARGS_FILE="$args_file" AGY_BIN="$fake" "$RALPH_BIN" "$prompt" --max 3 --log-dir "$dir/logs" -- --add-dir ../shared >"$out" 2>"$err"
  status=$?
  set -e

  assert_eq 0 "$status" "basic completion exit status"
  assert_contains "$dir/logs/state.txt" "completed_iteration=1" "completion iteration recorded"
  assert_contains "$dir/logs/state.txt" "stop_reason=complete" "completion stop reason recorded"
  assert_contains "$args_file" "-p" "agy print flag forwarded"
  assert_contains "$args_file" "--add-dir" "pass-through arg forwarded"
  assert_contains "$dir/logs/iteration-1.log" "<promise>COMPLETE</promise>" "assistant output logged"
}

run_max_iterations() {
  local dir="$TMP_ROOT/max"
  local fake="$dir/fake-agy"
  local prompt="$dir/PROMPT.md"
  local out="$dir/stdout.txt"
  local err="$dir/stderr.txt"
  local status

  mkdir -p "$dir"
  write_prompt "$prompt"
  cat > "$fake" <<'EOF'
#!/usr/bin/env bash
echo "not done"
EOF
  chmod +x "$fake"

  set +e
  AGY_BIN="$fake" "$RALPH_BIN" "$prompt" --max 2 --log-dir "$dir/logs" >"$out" 2>"$err"
  status=$?
  set -e

  assert_eq 1 "$status" "max iterations exit status"
  assert_contains "$dir/logs/state.txt" "stop_reason=max_iterations" "max iteration stop reason recorded"
  [[ -f "$dir/logs/iteration-1.log" ]] || fail "iteration-1.log missing"
  [[ -f "$dir/logs/iteration-2.log" ]] || fail "iteration-2.log missing"
  assert_not_contains "$dir/logs/iteration-1.log" "<promise>COMPLETE</promise>" "raw control message omitted from log"
}

run_nonzero_exit() {
  local dir="$TMP_ROOT/nonzero"
  local fake="$dir/fake-agy"
  local prompt="$dir/PROMPT.md"
  local out="$dir/stdout.txt"
  local err="$dir/stderr.txt"
  local status

  mkdir -p "$dir"
  write_prompt "$prompt"
  cat > "$fake" <<'EOF'
#!/usr/bin/env bash
echo "boom"
exit 7
EOF
  chmod +x "$fake"

  set +e
  AGY_BIN="$fake" "$RALPH_BIN" "$prompt" --max 2 --log-dir "$dir/logs" >"$out" 2>"$err"
  status=$?
  set -e

  assert_eq 7 "$status" "agy non-zero exit propagated"
  assert_contains "$dir/logs/state.txt" "stop_reason=agy_exit_7" "agy exit stop reason recorded"
  assert_contains "$dir/logs/iteration-1.log" "exit_status=7" "agy exit status logged"
}

run_forbidden_flag_rejected() {
  local dir="$TMP_ROOT/forbidden"
  local prompt="$dir/PROMPT.md"
  local out="$dir/stdout.txt"
  local err="$dir/stderr.txt"
  local status

  mkdir -p "$dir"
  write_prompt "$prompt"

  set +e
  "$RALPH_BIN" "$prompt" --log-dir "$dir/logs" -- --continue >"$out" 2>"$err"
  status=$?
  set -e

  assert_eq 2 "$status" "forbidden flag rejected with usage error"
  assert_contains "$err" "forbidden Antigravity resume flag" "forbidden flag error message"
}

run_fixed_string_promise() {
  local dir="$TMP_ROOT/fixed"
  local fake="$dir/fake-agy"
  local prompt="$dir/PROMPT.md"
  local out="$dir/stdout.txt"
  local err="$dir/stderr.txt"
  local status

  mkdir -p "$dir"
  write_prompt "$prompt"
  cat > "$fake" <<'EOF'
#!/usr/bin/env bash
echo "<promise>DONExxx</promise>"
EOF
  chmod +x "$fake"

  set +e
  AGY_BIN="$fake" "$RALPH_BIN" "$prompt" --promise 'DONE.*' --max 1 --log-dir "$dir/logs" >"$out" 2>"$err"
  status=$?
  set -e

  assert_eq 1 "$status" "promise matching is fixed-string, not regex"
  assert_contains "$dir/logs/state.txt" "stop_reason=max_iterations" "fixed-string non-match recorded as incomplete"
}

run_basic_completion
run_max_iterations
run_nonzero_exit
run_forbidden_flag_rejected
run_fixed_string_promise

echo "All smoke tests passed"
