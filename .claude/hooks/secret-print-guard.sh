#!/usr/bin/env bash
set -uo pipefail

payload=$(cat)
cmd=$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null)
[ -n "$cmd" ] || exit 0

START='(^|[;&|({`])[[:space:]]*(sudo[[:space:]]+)?'
END='[[:space:]]*($|[;&|)>])'
SEG='[^;&|]*'
SECRET_FILE='(^|[[:space:]/"'"'"'<=])(\.env(rc)?(\.[A-Za-z0-9_.-]+)?|appsettings[A-Za-z0-9_.-]*\.json)([[:space:]"'"'"';&|)]|$)'
READERS='(cat|less|more|head|tail|bat|batcat|grep|egrep|rg|sed|awk|tac|nl|strings|xxd|od)'
SECRET_VAR='\$\{?[A-Za-z0-9_]*(KEY|TOKEN|SECRET|PASSWORD|PASSWD|CONNECTION|CONNSTR)'

hit() { printf '%s' "$cmd" | grep -qE "$@"; }

why=""
if hit "${START}env${END}"; then
  why="bare env prints every variable"
elif hit "${START}printenv([[:space:]]|$|[;&|)>])"; then
  why="printenv prints variable values"
elif hit '/proc/[^[:space:]]*environ'; then
  why="/proc/*/environ holds a process's environment"
elif hit "${START}${READERS}([[:space:]]${SEG})?${SECRET_FILE}"; then
  why="reading .env, .envrc or appsettings*.json prints secrets"
elif hit "${START}jq([[:space:]]+-[A-Za-z]+)*[[:space:]]+['\"]?\.['\"]?([[:space:]]+-[A-Za-z]+)*${SECRET_FILE}" \
  || hit "${START}jq([[:space:]]+-[A-Za-z]+)*[[:space:]]+${SECRET_FILE}" \
  || hit -i "${START}jq${SEG}(connection|password|passwd|secret|token|key)${SEG}${SECRET_FILE}"; then
  why="jq on a secrets file must name a non-secret key path"
elif hit -i "${START}(echo|printf)${SEG}${SECRET_VAR}"; then
  why="echo/printf of a key, token, secret, password or connection variable"
elif hit "${START}(set|export|declare|typeset)${END}" \
  || hit "${START}export[[:space:]]+-p${END}" \
  || hit "${START}(declare|typeset)[[:space:]]+-[A-Za-z]*[xp][A-Za-z]*${END}"; then
  why="set/export/declare with no names dumps the environment"
elif hit "${START}direnv[[:space:]]+(export|dump|show_dump)"; then
  why="direnv export/dump prints the loaded values"
fi

[ -n "$why" ] || exit 0

cat >&2 <<MSG
Secret-printing command refused: $why.

Never print env, .envrc, .env, /proc/*/environ, appsettings secrets,
connection strings, keys or tokens.
Use the variables, do not show them:
  source .envrc >/dev/null 2>&1 && <cmd>
  direnv exec . <cmd>
  [ -n "\$API_KEY" ] && echo set
  jq '.Logging' appsettings.json   (a named non-secret key path)
MSG
exit 2
