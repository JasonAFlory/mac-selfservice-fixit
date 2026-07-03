#!/bin/bash
#
# renew-mdm-profile.sh
# ---------------------------------------------------------------------------
# Nudge the MDM enrollment profile to renew — refreshes the management channel
# without full re-enrolment.
#
# When to use: MDM commands delayed, configuration profiles not updating, or
# after APNs/network changes. Pairs well with jamf-framework-watchdog MDM_DEGRADED.
#
# May prompt for user approval on user-approved MDM enrolments.
# ---------------------------------------------------------------------------

set -u

echo "==> Renew MDM enrollment profile"
echo ""

echo "-- profiles renew -type enrollment"
output=$(profiles renew -type enrollment 2>&1) || rc=$?
echo "$output"
if [[ "${rc:-0}" -ne 0 ]] || echo "$output" | grep -qi "error:"; then
    echo "ERROR: profiles renew failed."
    echo "       Device may not be MDM-enrolled, or admin approval is required."
    exit 1
fi
echo "    OK"
echo ""

echo "Done. MDM channel renewal requested — allow a few minutes for push to recover."
