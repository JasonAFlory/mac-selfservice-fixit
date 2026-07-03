#!/bin/bash
#
# clear-user-caches.sh
# ---------------------------------------------------------------------------
# Safely clear the *current user's* ~/Library/Caches folder.
#
# When to use: apps misbehaving, disk space low, or stale cached data after
# an upgrade. Does NOT touch system caches or other users' data.
#
# Safe for the logged-in user. Run as that user (not root targeting another home).
# ---------------------------------------------------------------------------

set -u

CACHE_DIR="${HOME}/Library/Caches"

echo "==> Clear user caches"
echo "    Target: $CACHE_DIR"
echo ""

if [[ ! -d "$CACHE_DIR" ]]; then
    echo "Nothing to do — cache directory does not exist."
    exit 0
fi

# Measure size before (best effort)
before_kb=$(du -sk "$CACHE_DIR" 2>/dev/null | awk '{print $1}')
before_mb=$(( before_kb / 1024 ))
echo "-- Current size: ~${before_mb} MB"
echo ""

echo "-- Removing contents of $CACHE_DIR"
# Remove children only — keep the Caches folder itself
shopt -s dotglob nullglob
items=("$CACHE_DIR"/*)
shopt -u dotglob nullglob

if [[ ${#items[@]} -eq 0 ]]; then
    echo "    Cache folder is already empty."
    exit 0
fi

removed=0
for item in "${items[@]}"; do
    if rm -rf "$item"; then
        ((removed++)) || true
    else
        echo "    Warning: could not remove $(basename "$item")"
    fi
done

after_kb=$(du -sk "$CACHE_DIR" 2>/dev/null | awk '{print $1}')
reclaimed_mb=$(( (before_kb - after_kb) / 1024 ))

echo "    Removed $removed item(s)."
echo "    Reclaimed approximately ${reclaimed_mb} MB."
echo ""
echo "Done. Quit and reopen affected apps if issues persist."
