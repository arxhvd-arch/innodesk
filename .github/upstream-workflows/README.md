# Parked upstream workflows

These are RustDesk 1.5.5's own GitHub Actions workflows, kept unchanged for reference
and for comparing against future upstream releases. GitHub only runs workflows in
`.github/workflows/`, so nothing in this folder triggers.

InnoDesk builds with `.github/workflows/innodesk-windows.yml`, which is derived from the
`build-for-windows-flutter` job in `flutter-build.yml` here.
