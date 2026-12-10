#!/usr/bin/env bash
# Checks a pull request title against Conventional Commits, as the squash
# commit's subject: type(scope)!: summary. Reads TITLE, TYPES and SCOPES
# (space-separated; SCOPES empty: any scope, or none) and LOWERCASE ("true",
# the default: the summary mustn't start with a capitalized word). Prints
# every problem, and exits 1 if there's any.
set -euo pipefail

title=${TITLE-}
read -r -a types <<<"${TYPES-}"
read -r -a scopes <<<"${SCOPES-}"

fail() {
  echo "::error title=PR title::$1"
  failed=1
}
failed=0

pattern='^([a-z]+)(\(([^()]*)\))?(!)?: (.*)$'
if [[ ! $title =~ $pattern ]]; then
  fail "\"$title\" isn't type(scope): summary, or type: summary (Conventional Commits)"
  exit 1
fi
type=${BASH_REMATCH[1]}
has_scope=${BASH_REMATCH[2]}
scope=${BASH_REMATCH[3]}
summary=${BASH_REMATCH[5]}

if [[ " ${types[*]} " != *" $type "* ]]; then
  fail "type \"$type\" isn't one of: ${types[*]}"
fi

if [[ -n $has_scope ]]; then
  if [[ -z $scope ]]; then
    fail "empty scope: leave out the parentheses, or name one"
  elif ((${#scopes[@]} > 0)) && [[ " ${scopes[*]} " != *" $scope "* ]]; then
    fail "scope \"$scope\" isn't one of: ${scopes[*]}"
  fi
fi

if [[ -z ${summary//[[:space:]]/} ]]; then
  fail "no summary after the colon"
else
  if [[ $summary =~ ^[[:space:]] || $summary =~ [[:space:]]$ ]]; then
    fail "the summary starts or ends with a space"
  fi
  if [[ $summary == *. ]]; then
    fail "the summary ends with a full stop"
  fi
  # An all-caps first word (README, API, DOCX) is fine; "A" isn't
  first=${summary%% *}
  if [[ ${LOWERCASE-true} == true && $first =~ ^[A-Z] && ! $first =~ ^[A-Z0-9][A-Z0-9_.-]+$ ]]; then
    fail "the summary starts with a capital"
  fi
fi

if ((failed)); then exit 1; fi
echo "PR title OK: $title"
