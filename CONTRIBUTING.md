# Contributing to Ledge Custom

Thank you for helping improve **Ledge Custom**!

## Reporting Issues
- Include your macOS version, Mac model, and output from:
  ```bash
  "/Applications/Ledge Custom.app/Contents/MacOS/LedgeCustom" --diagnose
  ```
- Open an issue using the **Bug Report** template.

## Submitting Pull Requests
1. Fork `Siraj-134/ledge-custom` and create a feature branch.
2. Run unit tests and make sure the release build compiles cleanly:
   ```bash
   swift test
   swift build -c release
   ```
3. Keep changes focused and document user-facing behavior in `CHANGELOG.md`.
