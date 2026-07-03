#!/bin/bash
#
# restore-jamf-checkin.sh
# ---------------------------------------------------------------------------
# Re-establish Jamf management check-in when the framework is present but
# the device has gone stale or lost server contact.
#
# When to use: device shows in Jamf but hasn't checked in recently, or
# management commands aren't applying. Does NOT reinstall the framework.
#
# Requires: Jamf binary at /usr/local/bin/jamf (typically root via Self Service).
# ---------------------------------------------------------------------------

set -u

JAMF="/usr/local/bin/jamf"

echo "==> Jamf check-in restore"
echo ""

if [[ ! -x "$JAMF" ]]; then
    echo "ERROR: Jamf binary not found at $JAMF"
    echo "       This script cannot fix a missing framework — use your Jamf"
    echo "       policy to reinstall the client, or contact IT support."
    exit 1
fi

echo "-- Running: jamf manage"
if ! "$JAMF" manage; then
    echo "ERROR: jamf manage failed (exit $?)"
    exit 1
fi
echo "    OK"
echo ""

echo "-- Running: jamf recon"
if ! "$JAMF" recon; then
    echo "ERROR: jamf recon failed (exit $?)"
    exit 1
fi
echo "    OK"
echo ""

echo "Done. Check-in should refresh within a few minutes in Jamf Pro."
