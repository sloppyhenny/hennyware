# HennyWare V7

HennyWare is a free, local, read-only PC check toolkit for Roblox cheat checks, made by SloppyHenny as part of HennyLabs.

HennyWare V7 keeps all 59 checks and focuses on:
- **GUI improvements:** a cleaner layout, check cards with status dots, a summary bar, a results panel, and a stop button for long runs.
- **Severity labels:** every check gets one label: **HIGH**, **REVIEW**, **INFO**, or **OK**.
- **In-app results:** checks now run inside the app. Results stream into the built-in results panel with the original console colours. No more separate console windows.
- **Better reports:** Run All now saves an HTML report and a TXT report with a severity summary, check table, colour-coded details and a list of checks that were not run.

## Severity labels

| Label | Meaning |
| --- | --- |
| HIGH | A strong indicator. Review this check closely. |
| REVIEW | Worth a look. The output needs a person to judge it. |
| INFO | Information only. Nothing was flagged. |
| OK | Nothing was flagged by this check. |

The labels come from the colour of each output line: red lines become HIGH (unless they only say a check needs Administrator), yellow lines become REVIEW, green lines become OK, and cyan, grey and magenta lines stay INFO. A check gets the highest label found in its output. Flagged results are leads for manual review, not proof of cheating.

## How to run

1. Download and extract the HennyWare V7 folder or ZIP.
2. Run `HennyWareV7.bat`.
3. Read and accept the disclaimer.
4. Click a check to run it, or click **Run All + Save Report**.

If Windows blocks a file from the internet: right-click the ZIP before extracting, open Properties, tick **Unblock**, then extract.

Requirements: Windows 10 or 11 with Windows PowerShell 5.1 (included with Windows). No install is needed. Nothing is uploaded or downloaded. Run as Administrator to let BAM, Prefetch, USN journal, Amcache and Defender checks read their data.

## What is in the window

- **Sidebar:** Run All + Save Report, Stop Run, Export Report, Open Latest Report, Clear Results, folder shortcuts, an option to include slow checks, the severity legend, and the report folder path.
- **Status card:** current check, progress bar during Run All, and a status badge.
- **Summary bar:** live counts of HIGH, REVIEW, INFO and OK, plus how many checks have run.
- **Check tabs:** Roblox, Execution, Files, System, Network, Persistence, Accounts. Each card shows a coloured dot for its latest result and a SLOW tag for slow checks.
- **Results panel:** the selected check's name, category, duration, severity badge, a Re-run button, and colour-coded output.
- **Activity console:** a short log of what the app is doing.

## Reports

Run All + Save Report saves two files to `Desktop\HennyWare Reports\`:
- `HennyWare_V7_<date>_<time>.html`: open in any browser, share or print. It has severity badges, a summary table, colour-coded output and a "Not run in this report" list.
- `HennyWare_V7_<date>_<time>.txt`: plain text version with `[HIGH]`, `[REVIEW]`, `[INFO]` and `[OK]` tags.

Run All skips slow checks by default. Tick **Include slow checks in Run All** to include them. **Stop Run** stops the run and keeps the partial results on screen.

## Checks (59)

- **Roblox:** Install + Signatures, Loaded Modules, Roblox Log Review, Executor Leftovers (slow), Macro / Clicker Scan, FastFlags + Mods, Reinstall Timeline, Script Content Scan (slow), Browser Keyword History (slow).
- **Execution:** Recent Executions (BAM), Prefetch History, UserAssist, Log Tamper Check, Amcache Inventory (slow), ShimCache, PCA Launch Log, PowerShell History, Installed Programs, Process Tree, Open Windows, Command Line Review.
- **Files:** Recent Downloads, USN Deletes (slow), Recycle Bin, Recent Files, Download Origins (slow), Temp Unsigned Files (slow), Hidden User Files (slow), Renamed Executables (slow), Cleaner / Wiper Tools, Recent File Changes (slow).
- **System:** System Info, Defender + Exclusions, VM Check, Process Signatures, USB History, Forensic Settings, HWID Spoof Indicators, Boot + Driver Policy, Vulnerable Driver Scan (slow), HID Device Review, Defender Event History, Shadow Copies + Restore, Windows Security Baseline, Remote Access Review, Local Accounts + Admins.
- **Network:** Connections + Remote, DNS + Hosts, Network History, Adapters + Proxy + VPN, Firewall Rules, Listening Ports.
- **Persistence:** Startup Items, Scheduled Tasks, Services + Drivers, WMI Persistence, Winlogon + DLL Hijacks, Service Install Events.
- **Accounts:** Voluntary Account Review (an owner-present checklist; no credential scraping).

## Files

- `HennyWareV7.ps1`: the full app (single file).
- `HennyWareV7.bat`: launcher.

## Limitations

- Some checks need Administrator rights. Without it they show an INFO result that says so.
- Hardware IDs are shown as short SHA-256 fingerprints, not raw serials.
- Results depend on Windows records that may be missing, cleared or disabled. A clean result is not proof that nothing happened.
- The splash screen was kept from V6 on purpose. To skip it, remove the `Show-Splash` call near the end of the script.

## Support

Report bugs or request features at https://github.com/sloppyhenny/hennyware/issues or through the HennyLabs support page. Include your Windows version, the check name and the exported report if possible.
