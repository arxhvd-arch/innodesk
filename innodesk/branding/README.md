# InnoDesk brand assets

`kit/` is the InnoDesk brand and application asset kit supplied by Innobrains Technologies. It
contains:

- logos, including per-edition versions
- app icons for Support and Quick Support
- tray icons for six connection states
- a 42-icon UI set
- state illustrations
- splash and installer artwork
- design tokens

Its own [README](kit/README.md) describes each folder. The overview board is
[kit/00_Preview/brand_overview.png](kit/00_Preview/brand_overview.png).

Don't edit files in `kit/` by hand. Replace the kit as a whole when a new version arrives, then
run:

```
python innodesk/scripts/apply_branding.py --edition support   # or: quick
```

The script copies the edition's icons and logos over upstream's files. It also copies the UI icons
and illustrations into `flutter/assets/innodesk/`, which `pubspec.yaml` registers. CI runs it for
each edition before building. The committed tree holds the Support edition's files.

## Where the kit is used

| Kit asset | Used for |
|---|---|
| `02_App_Icons/app/innodesk_app.ico`, `quick_support/innodesk_quick_support.ico` | Executable icon and installer icon, per edition |
| `02_App_Icons/*/icon_*.png`, `master/*.svg` | `res/` PNGs, in-app icon |
| `01_Logos/editions/*` | Sidebar and Quick Support logo (SVG); upstream logo slots (PNG) |
| `04_UI_Icons/light/*.svg` | All InnoDesk UI icons. They are recoloured per theme in Flutter, so one set serves light and dark |
| `05_Illustrations/{light,dark}` | Empty and state screens |
| `08_Developer/design_tokens.json` | `flutter/lib/innodesk/inno_tokens.dart` (same values) |
| `03_Tray_Icons`, `06_Splash_Installer` | Not integrated yet. The tray icons need the tray code to follow connection state. The installer bitmaps need the WiX UI check |

The kit's README notes that the InnoDesk name has not been trademark-cleared.
