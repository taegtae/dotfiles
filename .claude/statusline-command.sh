#!/usr/bin/env bash
# Claude Code status line: token bar + model + output style (effort)

input=$(cat)

parse() {
  python -c "
import sys, json
try:
    d = json.loads(sys.stdin.read())
    print(d$1)
except:
    print('')
" <<< "$input" 2>/dev/null
}

model=$(python -c "
import sys, json
try:
    d = json.loads(sys.stdin.read())
    print(d.get('model', {}).get('display_name', 'Unknown'))
except:
    print('Unknown')
" <<< "$input")

style=$(python -c "
import sys, json
try:
    d = json.loads(sys.stdin.read())
    print(d.get('output_style', {}).get('name', ''))
except:
    print('')
" <<< "$input")

used_pct=$(python -c "
import sys, json
try:
    d = json.loads(sys.stdin.read())
    v = d.get('context_window', {}).get('used_percentage')
    print(v if v is not None else '')
except:
    print('')
" <<< "$input")

build_bar() {
  local pct="$1"
  local filled=$(python -c "print(min(10, round($pct/10)))")
  local empty=$((10 - filled))

  local colour
  if python -c "exit(0 if $pct <= 50 else 1)"; then colour="\033[32m"
  elif python -c "exit(0 if $pct <= 75 else 1)"; then colour="\033[33m"
  else colour="\033[31m"
  fi
  local reset="\033[0m"

  local bar=""
  for ((i=0; i<filled; i++)); do bar="${bar}█"; done
  for ((i=0; i<empty;  i++)); do bar="${bar}░"; done

  printf "${colour}[%s]${reset} %.0f%% used" "$bar" "$pct"
}

parts=()
parts+=("$(printf '\033[36m%s\033[0m' "$model")")

if [ -n "$style" ]; then
  parts+=("$(printf '\033[35meffort:\033[0m %s' "$style")")
else
  parts+=("$(printf '\033[35meffort:\033[0m default')")
fi

if [ -n "$used_pct" ] && [ "$used_pct" != "None" ]; then
  parts+=("$(build_bar "$used_pct")")
else
  parts+=("tokens: --")
fi

printf '%s' "${parts[0]}"
for ((i=1; i<${#parts[@]}; i++)); do
  printf '  |  %s' "${parts[$i]}"
done
printf '\n'
