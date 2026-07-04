# Photo Booth Recents.plist Rebuilder

Repairs and rebuilds the Photo Booth recent-items index on macOS by regenerating:

- `~/Pictures/Photo Booth Library/Recents.plist`

This is useful if Photo Booth opens with missing, out-of-order, or broken recent entries.

## What is in this repo

- `Photobooth_rebuild.sh.php`: Standalone PHP CLI script.
- `Photobooth_rebuild.sh`: Zsh wrapper that runs embedded PHP logic.

Both scripts do the same core job:

1. Read files from `~/Pictures/Photo Booth Library/Pictures`
2. Sort photo/movie filenames using known Photo Booth naming formats
3. Rebuild `Recents.plist`
4. Back up existing plist as `Recents.plist.bk.<timestamp>` before writing

## Requirements

- macOS
- PHP available in PATH (`php -v`)
- A valid Photo Booth library at:
  - `~/Pictures/Photo Booth Library/`

## Quick Start

From this project folder:

```bash
cd ~/Developer/PhotoBoothRepair
```

### Option A: Run the shell script (recommended)

```bash
chmod +x Photobooth_rebuild.sh
./Photobooth_rebuild.sh
```

### Option B: Run the PHP script directly

```bash
chmod +x Photobooth_rebuild.sh.php
./Photobooth_rebuild.sh.php
```

Or:

```bash
php Photobooth_rebuild.sh.php
```

## Safety and Backup

Before writing a new plist, the scripts rename the existing file:

- From: `Recents.plist`
- To: `Recents.plist.bk.<unix_timestamp>`

That backup stays in your Photo Booth Library folder and can be restored manually if needed.

## What gets changed

Only this file is rewritten:

- `~/Pictures/Photo Booth Library/Recents.plist`

No photo or movie files are modified.

## Troubleshooting

### Error: Failed to locate Photo Booth Library

Make sure this folder exists:

```bash
~/Pictures/Photo Booth Library/
```

If your library is in a different location, update `$libraryPath` in the script you are using.

### PHP not found

Install PHP (for example via Homebrew) and verify:

```bash
php -v
```

### Recents still looks wrong

- Confirm your files are in `Pictures/` inside the Photo Booth Library.
- Re-run the script.
- Quit and reopen Photo Booth.

## Notes

- The scripts support common Photo Booth filename patterns for both photos (`.jpg`) and movies (`.mov`).
- A timezone is set in PHP only to suppress warnings while parsing date/time strings.

## License

This project is based on work originally licensed under the MIT License.
