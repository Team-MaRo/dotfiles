#!/bin/bash
# Measures the places that fill up this Mac. Only reads, deletes nothing.
# Sizes are decimal gigabytes, as macOS shows them.
set -u

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tilde='~'

gb() { awk -v k="$1" 'BEGIN { printf "%6.1f GB", k * 1024 / 1e9 }'; }

# measure <order> <folder> <note>
measure() {
  [ -e "$2" ] || return
  local kb
  kb=$(timeout 45 du -sk "$2" 2>/dev/null | tail -1 | cut -f1)
  if [ -n "$kb" ]; then
    [ "$kb" -lt 100000 ] && return
    printf '%s  %s  |  %s\n' "$(gb "$kb")" "${2/#$HOME/$tilde}" "$3" >"$tmp/$1"
  else
    printf '%9s  %s  |  %s\n' 'over 45 s' "${2/#$HOME/$tilde}" "$3" >"$tmp/$1"
  fi
}

group() {
  local name=$1 i=0
  while IFS='|' read -r folder note; do
    [ -n "$folder" ] || continue
    i=$((i + 1))
    measure "$name-$(printf '%02d' $i)" "$folder" "$note" &
  done
}

group safe <<LIST
$HOME/Library/Caches/Homebrew|brew cleanup --prune=all
$HOME/go/pkg/mod|go clean -modcache
$HOME/Library/Caches/go-build|go clean -cache
$HOME/Library/pnpm|pnpm store prune (frees the unused part)
$HOME/Library/Caches/pnpm|rm -rf ~/Library/Caches/pnpm
$HOME/.cache/uv|uv cache prune (frees the unused part)
$HOME/.npm|npm cache clean --force
$HOME/Library/Caches/Yarn|rm -rf ~/Library/Caches/Yarn
$HOME/.composer/cache|composer clear-cache
$HOME/Library/Caches/composer|composer clear-cache
$HOME/Library/Caches/trivy|rm -rf ~/Library/Caches/trivy
$HOME/.iwf-dev/snapshots|rm -rf ~/.iwf-dev/snapshots/*
$HOME/Library/Caches/JetBrains/Toolbox/backup|JetBrains Toolbox, settings: "Frühere Versionen entfernen…"
LIST

group ask <<LIST
$HOME/Library/Caches/JetBrains|indexes of the installed IDEs, only folders of old versions
$HOME/Library/Caches/Google|only AndroidStudio folders of old versions
$HOME/Library/Application Support/Code/Backups|unsaved files in VS Code
$HOME/.gradle|downloaded again by the next Android build
$HOME/.claude/projects|chats, see "Claude" below
$HOME/Library/Logs|logs of all apps
$HOME/Projects|see "Projects" below
$HOME/Library/CloudStorage|files OneDrive keeps offline
$HOME/Library/Group Containers/HUAQ24HBR6.dev.orbstack|all of Docker, see "Docker" below
LIST

group keep <<LIST
$HOME/.lmstudio|LM Studio models
/Applications|apps
$HOME/Applications|apps
$HOME/Library/Android|Android SDK and NDK
$HOME/Library/Developer|Xcode data and simulators
LIST

(
  cd "$HOME/Projects" 2>/dev/null || exit
  for project in */; do
    project=${project%/}
    (
      kb=$(timeout 45 du -sk "$project" 2>/dev/null | tail -1 | cut -f1)
      last=$(git -C "$project" log -1 --format=%ad --date=format:%d.%m.%Y 2>/dev/null)
      printf '%s  %-34s last commit %s\n' "$(gb "${kb:-0}")" "$project" "${last:-none}" >"$tmp/project-$project"
    ) &
  done
  wait
) &

(
  timeout 20 docker system df 2>/dev/null || { echo 'Docker is not running.'; exit; }
  echo
  echo 'Volumes no container uses:'
  timeout 20 docker volume ls -qf dangling=true | while read -r volume; do
    if [[ $volume =~ ^[0-9a-f]{64}$ ]]; then
      echo '(unnamed)'
    elif [ -d "$HOME/Projects/${volume%%_*}" ]; then
      echo "$volume, project folder exists"
    else
      echo "$volume, no project folder"
    fi
  done | sort | uniq -c
) >"$tmp/docker" &

(
  cd "$HOME/.claude/projects" 2>/dev/null || exit
  prefix="$(printf '%s' "$HOME/Projects/" | tr '/' '-')"
  for folder in ./"$prefix"*/; do
    name=${folder#./"$prefix"}
    name=${name%/}
    [ -d "$HOME/Projects/$name" ] && continue
    printf '%s  %s, %s notes\n' "$(gb "$(du -sk "$folder" | tail -1 | cut -f1)")" "$name" \
      "$(find "$folder" -path '*/memory/*.md' ! -name MEMORY.md | wc -l | tr -d ' ')"
  done
) >"$tmp/claude" &

wait

section() {
  echo
  echo "== $1"
  cat "$tmp/$2"-* 2>/dev/null | sort -rn
}

df -k /System/Volumes/Data | tail -1 |
  awk '{ printf "Free: %.0f of %.0f GB (macOS adds what it can purge itself)\n", $4 * 1024 / 1e9, $2 * 1024 / 1e9 }'
section 'Safe: downloaded or built again when needed' safe
section 'Ask first' ask
section 'Stays' keep
section 'Projects' project
echo
echo '== Docker'
cat "$tmp/docker"
echo
echo '== Claude: chats of projects without a folder'
[ -s "$tmp/claude" ] && cat "$tmp/claude" || echo none
