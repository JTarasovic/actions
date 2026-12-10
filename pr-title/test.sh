#!/usr/bin/env bash
# check.sh against titles it must take and titles it must refuse.
set -uo pipefail

check=$(dirname "$0")/check.sh
failures=0

expect() {
  local want=$1 title=$2 types=$3 scopes=$4 lowercase=${5:-true} got
  if TITLE=$title TYPES=$types SCOPES=$scopes LOWERCASE=$lowercase bash "$check" >/dev/null 2>&1; then
    got=pass
  else
    got=fail
  fi
  if [[ $got == "$want" ]]; then
    echo "ok   ($want) $title"
  else
    echo "FAIL (wanted $want, got $got) $title"
    failures=$((failures + 1))
  fi
}

types="build chore ci docs feat fix perf refactor revert style test"
scopes="services ui release deps"

expect pass "feat: add Evening Prayer" "$types" ""
expect pass "feat(services): add Evening Prayer, Rite One" "$types" "$scopes"
expect pass "feat(services)!: rename a setting" "$types" "$scopes"
expect pass "feat!: drop the old format" "$types" ""
expect pass "chore(release): 0.3.0" "$types" "$scopes"
expect pass "build(deps): bump serde from 1.0.0 to 1.0.1" "$types" "$scopes"
expect pass "fix(anything): any scope when none are listed" "$types" ""
expect pass "docs: README for the new action" "$types" ""
expect pass "fix(docx): DOCX tables on half-letter" "$types" ""
expect pass "feat: Add Evening Prayer, with lowercase off" "$types" "" false
expect pass "docs: say what \$(this) does; quotes \" and 'too'" "$types" ""

expect fail "Add Evening Prayer" "$types" ""
expect fail "feat:add Evening Prayer" "$types" ""
expect fail "feat: " "$types" ""
expect fail "feat:" "$types" ""
expect fail "Feat: add Evening Prayer" "$types" ""
expect fail "feature: add Evening Prayer" "$types" ""
expect fail "feat(calendar): add a feast" "$types" "$scopes"
expect fail "feat(): add a feast" "$types" ""
expect fail "feat: add Evening Prayer." "$types" ""
expect fail "feat: Add Evening Prayer" "$types" ""
expect fail "feat: A Penitential Order" "$types" ""
expect fail "feat: Evening" "$types" ""
expect fail "feat:  add Evening Prayer" "$types" ""
expect fail "feat(services) : add Evening Prayer" "$types" "$scopes"
expect fail "Evening Prayer, Rite One (#75)" "$types" ""

if ((failures)); then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
