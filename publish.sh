#!/usr/bin/env bash
# Publish this folder to GitHub Pages with the account and git settings of another local repo.
# Usage: ./publish.sh [path-to-other-repo] [new-repo-name]
set -euo pipefail
cd "$(dirname "$0")"
FROM=${1:-../Folio}
NAME=${2:-task-order}

die() { echo "$*" >&2; exit 1; }
git -C "$FROM" rev-parse --git-dir >/dev/null 2>&1 || die "No git repo at $FROM. Pass its path: ./publish.sh /path/to/Folio"
SRC=$(git -C "$FROM" remote get-url origin 2>/dev/null) || die "$FROM has no 'origin' remote to copy."

# Keep everything before the repo name: protocol, SSH host alias, user name and owner.
SRC=${SRC%/}; BASE=${SRC%/*}
OWNER=${BASE##*[:/]}
[ -n "$OWNER" ] && [ "$BASE" != "$SRC" ] || die "Couldn't read the GitHub owner from $FROM's origin."
echo "Publishing as $OWNER/$NAME"

[ -d .git ] || { git init -q; git symbolic-ref HEAD refs/heads/main; }

# Copy the identity and credential settings that are set only inside the other repo.
for key in user.name user.email user.signingkey commit.gpgsign gpg.format core.sshCommand; do
  if value=$(git -C "$FROM" config --local --get "$key"); then git config --local "$key" "$value"; fi
done
{ git -C "$FROM" config --local --name-only --get-regexp '^credential\.' || true; } | sort -u | while read -r key; do
  git config --local --unset-all "$key" 2>/dev/null || true
  git -C "$FROM" config --local --get-all "$key" | while IFS= read -r value; do git config --local --add "$key" "$value"; done
done

if ! git rev-parse -q --verify HEAD >/dev/null; then
  git add index.html README.md publish.sh .nojekyll
  git commit -q -m "Add Task order, a task graph with topological sorting"
fi
git remote get-url origin >/dev/null 2>&1 || git remote add origin "$BASE/$NAME.git"

GH=
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  GH=1
  # With several gh accounts signed in, use the one that owns the other repo.
  if token=$(gh auth token --user "$OWNER" 2>/dev/null) && [ -n "$token" ]; then export GH_TOKEN=$token; fi
  gh repo view "$OWNER/$NAME" >/dev/null 2>&1 ||
    gh repo create "$OWNER/$NAME" --public --description "Task graph with topological sorting"
fi

git push -u origin main || die "
Push failed. If the repo doesn't exist yet, create an empty public one named
$NAME at https://github.com/new (owner $OWNER, no README), then run this again."

if [ -n "$GH" ] && { gh api "repos/$OWNER/$NAME/pages" >/dev/null 2>&1 ||
   gh api -X POST "repos/$OWNER/$NAME/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null; }; then
  echo "Live in a minute or two: $(gh api "repos/$OWNER/$NAME/pages" --jq .html_url)"
else
  echo "Pushed. Turn on Pages at https://github.com/$OWNER/$NAME/settings/pages"
  echo "(Deploy from a branch, main, / root). It will be at https://$OWNER.github.io/$NAME/"
fi
