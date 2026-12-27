#!/usr/bin/env bash
set -e

script=$(cd "$(dirname "$0")/.." && pwd)/z.sh
scratch=$(mktemp -d "${TMPDIR:-/tmp}/z-remove.XXXXXXXX")
scratch=$(cd "$scratch" && pwd)
trap 'rm -rf "$scratch"' EXIT

mkdir "$scratch/project.[1]" "$scratch/projectX1" "$scratch/other"
_Z_DATA="$scratch/z-data"
_Z_NO_PROMPT_COMMAND=1
. "$script"

cd "$scratch/project.[1]"
timestamp=$(date +%s)
printf '%s|16|%s\n' "$PWD" "$timestamp" >"$_Z_DATA"
printf '%s|12|%s\n' "$scratch/projectX1" "$timestamp" >"$scratch/expected"
printf '%s|4|%s\n' "$scratch/other" "$timestamp" >>"$scratch/expected"
cat "$scratch/expected" >>"$_Z_DATA"

_z -x >"$scratch/stdout" 2>"$scratch/stderr"
diff -u "$scratch/expected" "$_Z_DATA"
test ! -s "$scratch/stdout"
test ! -s "$scratch/stderr"
test ! -e "${_Z_DATA}-e"

_z -x
diff -u "$scratch/expected" "$_Z_DATA"

printf '%s|16|%s\n' "$PWD" "$timestamp" >"$_Z_DATA"
_z -x
test -f "$_Z_DATA"
test ! -s "$_Z_DATA"

rm "$_Z_DATA"
_z -x
test ! -e "$_Z_DATA"
