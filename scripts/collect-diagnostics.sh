#!/bin/bash
#
# collect-diagnostics.sh
# ---------------------------------------------------------------------------
# Self Service "report a problem" wrapper — runs mac-diag-collector if installed,
# otherwise tells the user how to get it.
#
# When to use: user needs to send diagnostics to IT; bundles this portfolio's
# mac-diag-collector tool when deployed alongside it.
# ---------------------------------------------------------------------------

set -u

# Common install locations (Jamf policy often drops into /usr/local/bin)
CANDIDATES=(
    "/usr/local/bin/mac-diag-collector.sh"
    "/usr/local/bin/mac-diag-collector"
    "${HOME}/dev/mac-diag-collector/mac-diag-collector.sh"
)

echo "==> Collect diagnostics"
echo ""

COLLECTOR=""
for path in "${CANDIDATES[@]}"; do
    if [[ -x "$path" ]]; then
        COLLECTOR="$path"
        break
    fi
done

if [[ -z "$COLLECTOR" ]]; then
    echo "mac-diag-collector is not installed on this Mac."
    echo ""
    echo "Ask IT to deploy it, or install from:"
    echo "  https://github.com/JasonAFlory/mac-diag-collector"
    echo ""
    echo "Manual fallback — run these and send output to IT:"
    echo "  sw_vers && system_profiler SPHardwareDataType"
    echo "  profiles status -type enrollment"
    exit 1
fi

echo "-- Running: $COLLECTOR"
echo ""
if ! "$COLLECTOR"; then
    echo "ERROR: diagnostic collector failed (exit $?)"
    exit 1
fi

echo ""
echo "Done. Find the zip on your Desktop and attach it to your support ticket."
