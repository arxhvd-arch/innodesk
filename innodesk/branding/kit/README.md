# InnoDesk — Brand & Application Asset Kit

A cohesive original geometric identity for the Windows-first private remote support product by Innobrains Technologies. Cobalt and navy follow the previously proposed palette. The mark combines open screen corners, a two-way connection arrow and a monitor stand.

## Folder guide

- `00_Preview`: overview board.
- `01_Logos`: horizontal, endorsed, stacked, light, dark, monochrome, blue and edition wordmarks. All SVG lettering is outlined; PNGs are transparent. Use white or dark variants on appropriate backgrounds.
- `02_App_Icons`: vector masters, 16–1024 px PNGs, and multi-resolution Windows ICO for Support and Quick Support.
- `03_Tray_Icons`: dark/light taskbar variants, ready/connecting/session/offline/error/neutral. Choose according to Windows taskbar theme, not application theme.
- `04_UI_Icons`: consistent 24-unit outline SVG set, 48 px PNG exports, light/dark/accent.
- `05_Illustrations`: transparent 480×300 SVG and 960×600 PNG state illustrations.
- `06_Splash_Installer`: light/dark splash art for both editions at two sizes, and installer banner/dialog SVG, PNG and 24-bit BMP at standard WiX-style sizes. Confirm your installer template uses those dimensions before integration. Splash artwork is static; replace progress decoration with real progress UI if needed.
- `07_Web`: favicon assets, header logos and social preview cards.
- `08_Developer`: JSON/CSS design tokens and Flutter color constants.

## Integrate in the RustDesk fork

Use the edition-specific ICO in Windows runner resources and installer configuration. Use the SVG/PNG logos in Flutter; SVG rendering may require an existing compatible SVG package. Adapt paths to the pinned upstream release. Register UI assets in pubspec.yaml. Choose tray icons from the taskbar theme and real session state. No asset is a functional security indicator without connection to real state. Preserve upstream license and attribution.

The vector geometry and outlined wordmarks are editable in vector design software. No font files are included. The kit is design assets only; it does not include a compiled client or actual installer and has not been integrated or tested in a Windows RustDesk build. The InnoDesk name has not been trademark-cleared.
