#!/bin/bash
#
# reset-printing.sh
# ---------------------------------------------------------------------------
# Reset the printing system: cancel all jobs and remove/re-add print queues.
#
# When to use: print jobs stuck, "printer offline", or queues corrupted after
# driver updates. Disruptive — confirm before running.
#
# Usage:  ./reset-printing.sh          # interactive confirm
#         ./reset-printing.sh --yes    # skip confirm (Self Service / automation)
#         ./reset-printing.sh --dry-run
#
# Typically requires root (Jamf Self Service runs as root).
# ---------------------------------------------------------------------------

set -u

DRY_RUN=0
SKIP_CONFIRM=0

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --yes|-y)  SKIP_CONFIRM=1 ;;
        --help|-h)
            echo "Usage: $0 [--dry-run] [--yes]"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            exit 2
            ;;
    esac
done

echo "==> Reset printing system"
echo "    This will cancel ALL print jobs and remove ALL printer queues."
echo "    You will need to re-add printers afterwards."
echo ""

if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would cancel jobs and reset printing system."
    exit 0
fi

if [[ "$SKIP_CONFIRM" -eq 0 ]]; then
    read -r -p "Type YES to continue: " answer
    if [[ "$answer" != "YES" ]]; then
        echo "Aborted."
        exit 0
    fi
fi

echo "-- Cancelling all print jobs"
if ! cancel -a 2>/dev/null; then
    echo "    Note: cancel -a returned non-zero (may be no jobs)."
fi
echo "    OK"
echo ""

echo "-- Resetting printing system (cupsresetprintingsystem)"
if ! cupsresetprintingsystem; then
    echo "ERROR: cupsresetprintingsystem failed (exit $?)"
    echo "       Try running with sudo / via Self Service as root."
    exit 1
fi
echo "    OK"
echo ""

echo "Done. Re-add your printers from System Settings → Printers & Scanners."
