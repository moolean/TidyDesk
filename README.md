# TidyDesk

TidyDesk is a native macOS file organizer for Downloads and Desktop.

It scans local folders, previews a safe organize plan, and only moves selected files after confirmation. The app is designed for local-first file cleanup, with rules for documents, images, training data, presentations, compressed archives, installers, and large files.

## Features

- Menu bar and main window experience
- Preview-before-moving workflow
- Editable extension-based rules
- Training data, presentation, compressed archive, document, and image categories
- Large-file badge without overriding file category
- Undo for the last organize action
- Local history
- Repeatable app packaging script

## Build

```bash
swift test --scratch-path .build
./script/package_app.sh
```

The packaged app is written to:

```text
outputs/TidyDesk.app
```

## Current Distribution Notes

This early release is packaged for local use with ad-hoc signing. Developer ID signing, notarization, and Sparkle-based online updates are planned follow-ups.
