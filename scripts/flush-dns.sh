#!/bin/bash
#
# flush-dns.sh
# ---------------------------------------------------------------------------
# Flush the local DNS cache and restart mDNSResponder.
#
# When to use: websites won't load, VPN/DNS changes not taking effect, or
# "server not found" errors that other devices don't see.
#
# Safe to run anytime. No sudo required on most macOS versions.
# ---------------------------------------------------------------------------

set -u

echo "==> Flushing DNS cache"
echo ""

echo "-- dscacheutil -flushcache"
if ! dscacheutil -flushcache; then
    echo "ERROR: dscacheutil failed (exit $?)"
    exit 1
fi
echo "    OK"
echo ""

echo "-- killall -HUP mDNSResponder"
if ! killall -HUP mDNSResponder 2>/dev/null; then
    # mDNSResponder may not be running on some configurations
    echo "    Note: mDNSResponder was not running (this is usually fine)."
else
    echo "    OK"
fi
echo ""

echo "Done. DNS cache flushed. Retry the failing site or reconnect VPN."
