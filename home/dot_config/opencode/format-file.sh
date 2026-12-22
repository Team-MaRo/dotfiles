#!/bin/bash
# Formats one file with the tools its project has configured: the nearest config
# upwards from the file decides. Without one, the file stays as it is.
# IWF projects (local stack in docker/run) run the tool in the container.
set -u

[ -f "${1:-}" ] || exit 0
FILE="$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")"
REPO="$(git -C "$(dirname "$FILE")" rev-parse --show-toplevel 2>/dev/null)" || exit 0

# Prints the nearest file matching one of the patterns, from the file's folder up to the repo root.
find_up() {
  local dir pattern match
  dir="$(dirname "$FILE")"
  while :; do
    for pattern in "$@"; do
      for match in "$dir"/$pattern; do
        [ -f "$match" ] && { echo "$match"; return 0; }
      done
    done
    [ "$dir" = "$REPO" ] || [ "$dir" = / ] && return 1
    dir="$(dirname "$dir")"
  done
}

is_iwf() {
  [ -f "$REPO/.iwf.yml" ] || [ -f "$REPO/docker/run/docker-compose.yml.dist" ]
}

# run_tool <config> <container command> <binary on the host> <arguments...>
# Runs in the config's folder and appends the file's path relative to it.
run_tool() {
  local dir rel in_container="$2" binary="$3"
  dir="$(dirname "$1")"
  rel="${FILE#"$dir"/}"
  shift 3

  if is_iwf; then
    local sub="${dir#"$REPO"}"
    # iwf puts the command into sh -c "...", where $, ` and quotes would be interpreted
    case "$sub$rel" in *[\'\"\`\$\\]*) echo "format-file: unsupported characters in $rel" >&2; return 1 ;; esac
    (cd "$REPO" && iwf run "cd '/app$sub' && $in_container $* '$rel'" </dev/null)
    return
  fi

  binary="$(cd "$dir" && find_binary "$binary")" || { echo "format-file: tool is not installed in $dir" >&2; return 1; }
  (cd "$dir" && "$binary" "$@" "$rel" </dev/null)
}

find_binary() {
  local path
  for path in "node_modules/.bin/$1" "$REPO/node_modules/.bin/$1" "vendor/bin/$1" "tools/vendor/bin/$1"; do
    [ -x "$path" ] && { echo "$path"; return 0; }
  done
  return 1
}

status=0
case "$FILE" in
  *.php)
    if config="$(find_up .php-cs-fixer.php .php-cs-fixer.dist.php)"; then
      run_tool "$config" php-cs-fixer php-cs-fixer fix "--config=$(basename "$config")" --path-mode=intersection || status=$?
    fi
    exit "$status"
    ;;
  *.js | *.jsx | *.mjs | *.cjs | *.ts | *.tsx | *.mts | *.cts)
    if config="$(find_up 'eslint.config.*' '.eslintrc*')"; then
      run_tool "$config" 'yarn eslint' eslint --fix || status=$?
    fi
    ;;
esac

if config="$(find_up '.prettierrc*' 'prettier.config.*')"; then
  run_tool "$config" 'yarn prettier' prettier --write --ignore-unknown || status=$?
fi
exit "$status"
