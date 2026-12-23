#!/bin/bash
# Lists what would be lost if ~/Projects/<name> were deleted, and what else belongs to it in
# Docker and Claude. Changes nothing apart from fetching. Prints names and sizes, no contents.
set -u
export LC_ALL=C

name=${1:?usage: project.sh <folder in ~/Projects>}
cd "$HOME/Projects/$name" || exit 1

count() { wc -l | tr -d ' '; }

echo "##### $name ($(timeout 30 du -sh . 2>/dev/null | cut -f1))"
if git rev-parse --git-dir >/dev/null 2>&1; then
  git remote get-url origin 2>/dev/null || echo 'NO REMOTE: this folder is the only copy'
  # Without a fresh fetch, a branch deleted on the server still looks pushed.
  if [ -n "$(git remote)" ]; then
    timeout 40 git fetch -q --all --prune && echo 'fetch: ok' || echo 'fetch: FAILED, the results below may be stale'
  fi
  echo "changes: $(git status --porcelain --untracked-files=all | count), stashes: $(git stash list | count), worktrees: $(git worktree list | count), files hidden from git status: $(git ls-files -v | grep -c '^[a-zS]')"
  git status --porcelain --untracked-files=all | head -15
  git for-each-ref refs/heads --format='%(refname:short)' | while read -r branch; do
    echo "branch $branch: $(git rev-list --count "$branch" --not --remotes) commits not on a server"
  done
  echo "commits only a tag or a detached HEAD holds: $(git log HEAD --tags --not --branches --remotes --oneline 2>/dev/null | count)"

  echo
  echo 'Own work that was discarded (dropped stashes, reset commits), newest first:'
  { git reflog --all --format=%H; timeout 30 git fsck --no-reflogs 2>/dev/null | awk '$2 == "commit" { print $3 }'; } |
    sort -u | git rev-list --no-walk --stdin 2>/dev/null | while read -r commit; do
    [ -n "$(git for-each-ref --contains "$commit" --count=1 refs/remotes refs/tags refs/heads)" ] ||
      git log -1 --format='%ad %h %s' --date=short "$commit"
  done | grep -vE ' (index on|untracked files on|delete_branch:)' | sort -r | head -12 | cut -c1-140

  echo
  echo 'Packages with a git clone of their own that has local work:'
  find . -mindepth 3 -maxdepth 5 -name .git -not -path './.git/*' -prune 2>/dev/null | while read -r git; do
    clone=${git%/.git}
    local_work=$(git -C "$clone" status --porcelain 2>/dev/null | count)/$(git -C "$clone" rev-list --count --branches HEAD --not --remotes --tags 2>/dev/null)/$(git -C "$clone" stash list 2>/dev/null | count)
    [ "$local_work" = 0/0/0 ] || echo "  $clone changes/commits/stashes: $local_work"
  done

  echo
  echo 'Files git ignores, without dependencies, caches and builds:'
  git ls-files -o -i --exclude-standard --directory |
    grep -vE '(^|/)(node_modules|vendor|target|build|dist|\.idea|\.gradle|\.dart_tool|__pycache__|\.[a-z.-]*cache[a-z-]*)/|(^|/)(\.DS_Store|[^/]*cache)$' |
    head -60 | while read -r file; do
    printf '  %6s  %s  %s\n' "$(du -sh "$file" 2>/dev/null | cut -f1)" "$(/usr/bin/stat -f %Sm -t %d.%m.%Y "$file" 2>/dev/null)" "$file"
  done
else
  echo 'NOT A GIT REPOSITORY: this folder is the only copy'
  ls -la
fi

echo
echo 'Docker:'
# The compose project can be named differently from the folder.
projects=$(docker ps -a --format '{{.Label "com.docker.compose.project"}} {{.Label "com.docker.compose.project.working_dir"}}' 2>/dev/null |
  awk -v dir="$PWD" 'index($2, dir) == 1 { print $1 }' | sort -u | paste -sd'|' -)
pattern="^(${projects:+$projects|}$name)"
docker ps -a --format '{{.Names}}, {{.Status}}' 2>/dev/null | grep -E "$pattern" | sed 's/^/  container /'
docker volume ls -q 2>/dev/null | grep -E "${pattern}_" | sed 's/^/  volume /'
docker images --format '{{.Repository}}:{{.Tag}}, {{.Size}}' 2>/dev/null | grep -E "/${pattern#^}(-base)?:" | sed 's/^/  image /'

echo
echo 'Claude:'
claude="$HOME/.claude/projects/$(printf '%s' "$PWD" | tr '/.' '--')"
if [ -d "$claude" ]; then
  echo "  $(du -sh "$claude" | cut -f1) of chats"
  find "$claude" -path '*/memory/*.md' ! -name MEMORY.md | while read -r note; do
    echo "  note $(basename "$note"): $(grep -m1 '^description:' "$note" | cut -c14-160)"
  done
fi
