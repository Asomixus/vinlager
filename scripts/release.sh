#!/usr/bin/env bash
# Slipper main til produksjon: spoler origin/production fram til origin/main.
# Kun fast-forward — production skal alltid være en eksakt tidligere versjon av main.
set -euo pipefail

SOURCE=main
TARGET=production
REMOTE=origin

die() { echo "❌ $*" >&2; exit 1; }

cd "$(git rev-parse --show-toplevel)"

# 1. Rett branch
current=$(git symbolic-ref --short -q HEAD || true)
[ "$current" = "$SOURCE" ] || die "Du står på '${current:-detached HEAD}'. Bytt til $SOURCE først (git switch $SOURCE)."

# 2. Ren arbeidskatalog (ingen endrede, stagede eller usporede filer)
if [ -n "$(git status --porcelain)" ]; then
  git status --short
  die "Arbeidskatalogen er ikke ren. Commit eller stash endringene først."
fi

# 3. Lokal main må være lik origin/main (alt pushet, ingenting nytt å hente)
git fetch --quiet "$REMOTE"
local_sha=$(git rev-parse "$SOURCE")
remote_sha=$(git rev-parse "$REMOTE/$SOURCE")
if [ "$local_sha" != "$remote_sha" ]; then
  ahead=$(git rev-list --count "$REMOTE/$SOURCE..$SOURCE")
  behind=$(git rev-list --count "$SOURCE..$REMOTE/$SOURCE")
  die "$SOURCE er ikke i synk med $REMOTE/$SOURCE ($ahead foran, $behind bak). Push/pull først."
fi

# 4. production må kunne spoles fram (ingen commits som ikke finnes i main)
if git rev-parse -q --verify "$REMOTE/$TARGET" >/dev/null; then
  git merge-base --is-ancestor "$REMOTE/$TARGET" "$SOURCE" \
    || die "$REMOTE/$TARGET har commits som ikke finnes i $SOURCE. Rydd opp manuelt før release."
  range="$REMOTE/$TARGET..$SOURCE"
  [ -n "$(git rev-list "$range")" ] || { echo "✅ $TARGET er allerede lik $SOURCE — ingenting å slippe."; exit 0; }
  echo "Følgende commits går til $TARGET:"
  git log --oneline "$range"
else
  echo "⚠️  $REMOTE/$TARGET finnes ikke — den opprettes fra $SOURCE ($(git log -1 --oneline "$SOURCE"))."
fi

# 5. Bekreftelse
echo
read -r -p "Slippe til $TARGET? [y/N] " answer
[[ "$answer" =~ ^[yYjJ]$ ]] || die "Avbrutt."

# Push uten å røre lokale brancher. Fast-forward-only håndheves av git (ingen --force).
git push "$REMOTE" "$SOURCE:refs/heads/$TARGET"
echo "✅ $TARGET er nå på $(git rev-parse --short "$SOURCE"). GitHub Actions bygger :$TARGET-imaget."
