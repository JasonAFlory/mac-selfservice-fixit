# mac-selfservice-fixit

A pack of small, one-click self-remediation scripts for the most common Mac endpoint
issues — designed for **Jamf Self Service** policies, but each script runs standalone
from Terminal.

Ticket-deflection goal: give users (or L1) the right fix without waiting for a tech visit.

## Scripts

| Script | User problem | What it does |
|---|---|---|
| `restore-jamf-checkin.sh` | Device not checking in / policies not applying | `jamf manage` + `jamf recon` |
| `flush-dns.sh` | Sites won't load, DNS/VPN changes stuck | Flush DNS cache + HUP mDNSResponder |
| `reset-printing.sh` | Stuck print jobs, broken queues | Cancel jobs + `cupsresetprintingsystem` (confirm guard) |
| `clear-user-caches.sh` | App glitches, low disk space | Clear `~/Library/Caches`, show reclaimed MB |
| `renew-mdm-profile.sh` | MDM commands delayed | `profiles renew -type enrollment` |
| `rebuild-spotlight.sh` | Search broken / missing files | `mdutil -E /` (background reindex) |
| `collect-diagnostics.sh` | "Report a problem" | Runs [mac-diag-collector](https://github.com/JasonAFlory/mac-diag-collector) if installed |

## Standalone usage

```bash
chmod +x scripts/*.sh
./scripts/flush-dns.sh
./scripts/clear-user-caches.sh
./scripts/reset-printing.sh --dry-run   # preview only
./scripts/reset-printing.sh --yes       # skip interactive confirm
```

## Jamf Self Service wiring

1. **Policy** → Payloads → **Scripts** → upload the `.sh` file.
2. Set **Priority** and a clear button name (match the user problem, not the filename).
3. **Scope** to the symptom cohort (e.g. printing issues → `reset-printing.sh`).
4. Self Service runs as **root** — scripts that need admin (`reset-printing`, `rebuild-spotlight`,
   `restore-jamf-checkin`) work without extra `sudo` in the script.
5. For `clear-user-caches.sh`, deploy a **second policy** scoped to logged-in user context,
   or use `jamf policy` with a user-triggered policy — it must run as the user whose caches
   you are clearing.

Pair with **jamf-framework-watchdog** for diagnosis before remediation on management issues.

## Requirements

- macOS only
- No dependencies — bash + built-in macOS commands
- Some scripts need root (typically satisfied by Self Service)

## License

MIT — Copyright Jason Flory
