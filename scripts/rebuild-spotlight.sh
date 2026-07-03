#!/bin/bash
#
# rebuild-spotlight.sh
# ---------------------------------------------------------------------------
# Rebuild the Spotlight search index on the boot volume.
#
# When to use: Finder search returns nothing, Spotlight stuck indexing, or
# missing files in search results. Runs in background after kick-off.
#
# Requires admin for mdutil -E on some macOS versions.
# ---------------------------------------------------------------------------

set -u

VOLUME="/"

echo "==> Rebuild Spotlight index"
echo "    Volume: $VOLUME"
echo "    This may take 30–60+ minutes in the background."
echo ""

echo "-- mdutil -E $VOLUME"
output=$(mdutil -E "$VOLUME" 2>&1) || true
echo "$output"
if echo "$output" | grep -qi "error:"; then
    echo "ERROR: mdutil reported an error (root may be required)."
    echo "       Try via Self Service (root) or contact IT."
    exit 1
fi
echo "    OK — indexing restarted."
echo ""

echo "Done. Spotlight will re-index in the background. CPU use may spike briefly."
