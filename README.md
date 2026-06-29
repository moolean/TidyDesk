<p align="center">
  <img src="Resources/Generated/TidyDesk-AppIcon.png" width="140" alt="TidyDesk app icon">
</p>

<h1 align="center">TidyDesk</h1>

<p align="center">
  A calm, native macOS file organizer for Downloads, Desktop, training data, decks, archives, and everyday clutter.
</p>

<p align="center">
  <a href="https://github.com/moolean/TidyDesk/releases/latest"><strong>Download the latest release</strong></a>
  ·
  <a href="#features">Features</a>
  ·
  <a href="#roadmap">Roadmap</a>
</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-macOS-111111">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-5.9-orange">
  <img alt="Release" src="https://img.shields.io/github/v/release/moolean/TidyDesk">
  <img alt="License" src="https://img.shields.io/badge/license-TBD-lightgrey">
</p>

## Why TidyDesk?

Downloads and Desktop become messy fast: screenshots, PDFs, decks, zip files, datasets, installers, and one-off files all land in the same place. TidyDesk gives you a safer way to clean up.

Instead of silently moving files in the background, TidyDesk scans your folders, builds a clear organize plan, and waits for you to confirm. You stay in control.

## Features

- **Preview before moving**  
  See exactly what TidyDesk plans to organize before anything changes.

- **Native macOS app**  
  Menu bar entry, main window, settings window, keyboard commands, and a polished macOS icon.

- **Smart file categories**  
  Built-in rules for images, documents, training data (`.jsonl`), presentations (`.pptx`), compressed archives (`.zip`, `.rar`, `.7z`, and more), installers, screenshots, and large files.

- **Editable rules**  
  Customize extension-based rules and destination folders from Settings.

- **Safe undo**  
  Undo the last organize action. If the original path is already occupied, TidyDesk restores with a safe `-restored-1` name instead of overwriting.

- **Local-first**  
  No accounts, no uploads, no cloud service. TidyDesk reads local file metadata and moves only the files you approve.

## Download

Grab the latest zip from GitHub Releases:

**[Download TidyDesk](https://github.com/moolean/TidyDesk/releases/latest)**

After downloading:

1. Unzip `TidyDesk-0.1.0.zip`.
2. Move `TidyDesk.app` to your Applications folder if you want.
3. Open the app.

This early release is ad-hoc signed for local use and is not notarized yet, so macOS may ask you to confirm that you want to open it.

## Default Organization

TidyDesk starts with conservative defaults:

| Category | Examples | Default Destination |
| --- | --- | --- |
| Training Data | `.jsonl` | `~/Documents/TidyDesk/Training Data` |
| Presentations | `.pptx` | `~/Documents/TidyDesk/Presentations` |
| Compressed Archives | `.zip`, `.rar`, `.7z`, `.tar`, `.gz` | `~/Documents/TidyDesk/Compressed Archives` |
| Documents | `.pdf`, `.docx`, `.txt`, `.md` | `~/Documents/TidyDesk/Documents` |
| Images | `.png`, `.jpg`, `.heic`, `.webp` | `~/Pictures/TidyDesk/Images` |
| Screenshots | Screenshot-style filenames | `~/Pictures/TidyDesk/Screenshots` |

Installers and large files are surfaced for review instead of being silently cleaned up.

## Build from Source

```bash
swift test --scratch-path .build
./script/package_app.sh
```

The packaged app is written to:

```text
outputs/TidyDesk.app
```

For development launch:

```bash
./script/build_and_run.sh
```

## Roadmap

- Sparkle-based in-app updates using GitHub Releases
- Developer ID signing and notarization
- Better first-run onboarding
- Rule import/export
- Optional scheduled scans
- More advanced duplicate and old-installer review tools

## Status

TidyDesk is young, useful, and still growing. Feedback, issues, and ideas are very welcome.
