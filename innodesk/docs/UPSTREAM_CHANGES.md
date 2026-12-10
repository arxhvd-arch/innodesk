# Changes to upstream files

InnoDesk keeps edits to RustDesk's own files small and marks each one in the code with an
`InnoDesk:` comment. This list is the checklist for merging a new upstream release: re-apply or
re-check every entry.

New files under `src/innodesk.rs`, `innodesk/` and `.github/workflows/innodesk-*.yml` are not
listed, because they cannot conflict.

| File | Change | Reason |
|---|---|---|
| `.github/workflows/*` | Upstream workflows moved to `.github/upstream-workflows/` | Stops builds for other platforms from running on push or schedule and using up Actions minutes |
| `src/lib.rs` | `pub mod innodesk;` | Registers the InnoDesk configuration module |
| `src/common.rs` → `load_custom_client` | Calls `innodesk::apply()` instead of reading `custom.txt`. The upstream body is kept as `upstream_load_custom_client` | Settings are compiled in, so no file next to the exe can rename or re-point the client |
| `src/common.rs` → `read_custom_client` | Ignores the supplied config and applies InnoDesk's. The upstream body is kept as `upstream_read_custom_client` | Same reason. This also covers the custom-client update path |
| `src/common.rs` → `do_check_software_update` | Returns an error immediately | Never contact `api.rustdesk.com`. A stock RustDesk update must not replace InnoDesk. InnoDesk's signed update channel will replace it (phase 5) |
| `src/platform/windows.rs` → `get_license_from_exe_name` | Always returns an error | Upstream reads a server host and key from the exe file name (`rustdesk-host=…`). InnoDesk's server is fixed at build time |
| `src/client.rs` → `Client::_start` | Refuses `id@server` and `id@public` targets | Prevents connections through RustDesk's public servers or any other server |
| `res/icon.ico`, `res/tray-icon.ico`, `res/icon.png`, `res/32x32.png`, `res/64x64.png`, `res/128x128.png`, `res/128x128@2x.png`, `flutter/windows/runner/resources/app_icon.ico`, `flutter/assets/icon.svg` | Replaced with InnoDesk artwork by `innodesk/scripts/apply_branding.py` | Branding. After an upstream merge, take upstream's version and re-run the script |
| `flutter/assets/icon.png`, `logo_light.png`, `logo_dark.png` (new files that upstream looks for) | Added. Force-added because upstream's `.gitignore` excludes `*png` | Upstream's `loadIcon()` and `loadLogo()` show these when present |
| `src/flutter_ffi.rs` → `main_get_app_name_sync` | Returns `innodesk::display_name()` | Window titles and UI text say "InnoDesk Quick Support" instead of the internal name `InnoDeskQS` |
| `src/lang.rs` → `translate_locale` | Replaces "RustDesk" in UI strings with the display name | Same reason. `powered_by_me` (the upstream credit) is still excluded from replacement, as upstream does |
| `flutter/windows/runner/Runner.rc` | File properties: Innobrains Technologies, InnoDesk, version 1.0.0. The copyright line keeps the RustDesk/Purslane attribution | Windows file properties |
| `res/msi/preprocess.py` → `update_license_file` | Skips the rewrite for InnoDesk | Upstream replaces "RustDesk" and "Purslane" with the app name in `License.rtf` (Purslane's privacy policy). That would misattribute copyright and invent an Innobrains policy. `innodesk/scripts/prepare_msi.py` installs InnoDesk's own notice text instead |
| Icon and logo files listed above | Now come from the Innobrains brand kit (`innodesk/branding/kit`), per edition, through `apply_branding.py --edition` | Supplied brand kit replaces the generated mark |
| `flutter/pubspec.yaml` | Registers `assets/innodesk/**` | InnoDesk UI icons, illustrations and logos |
| `flutter/lib/common.dart` → `MyTheme.lightTheme` / `darkTheme` | Wrapped in `innoApplyLight` / `innoApplyDark`. `accent`, `accent50`, `accent80` and `button` set to #245BEB | Every window uses the InnoDesk palette and type |
| `flutter/lib/desktop/pages/desktop_home_page.dart` → `build` | Returns the InnoDesk Support or Quick Support layout. The upstream layout stays below, unused | Keeps upstream's state: timers, help cards, window sizing |
| `flutter/lib/desktop/pages/connection_page.dart` | `ConnectionPage` takes `innoDeviceCard`/`innoNotices`. `build` returns the InnoDesk dashboard. The ID autocomplete moved unchanged into `_buildIdAutocomplete` | Reuses upstream's ID input, autocomplete and peer list |
| `flutter/windows/runner/main.cpp` | Default window 1000×680 | Spec's default size |
| `src/flutter_ffi.rs` | New: `innodesk_set_peer_view_only`, `innodesk_info` | The "View only" connection mode sets the peer's stored view-only flag, which the session enforces. The UI also reads product, edition and support contacts |
| `flutter/lib/desktop/pages/server_page.dart` → `buildConnectionCard` | Returns `_InnoConnectionCard`, the customer's request and session panel. Upstream's `_PrivilegeBoard` and `_CmControlPanel` are reused for accepted sessions | Consent-first request screen: requester shown as "not verified", access type, time received, per-permission toggles (`cmSwitchPermission`). Unanswered requests are rejected after 60 s (`cmCloseConnection`). After accepting, the window stays visible; upstream minimizes it |
| `flutter/lib/consts.dart` | Connection manager window 380×580 (780×580 with chat) | Room for the request details |
| `src/flutter_ffi.rs` | New: `innodesk_verify_signature`. `innodesk_info` also returns `portal_url` and `verify_configured` | Quick Support checks the portal's Ed25519 signature on a "verified technician" answer against the key compiled into the core (`INNODESK_VERIFY_KEY`) |
| `flutter/lib/desktop/pages/remote_page.dart` → `initState` / `dispose` | Starts an `InnoSessionReporter` after `FFI.start`; ends it when the session closes (detaches it when the tab moves to another window) | Session tracking in the staff portal, and the "started" report that lets the customer's app verify the technician. No-op when the technician is not signed in |
| `flutter/lib/desktop/pages/file_manager_page.dart` → `initState` / `dispose` | Same reporter, mode `file` | Same reason, for file transfer sessions |
| `flutter/lib/desktop/pages/server_page.dart` → `_InnoConnectionCard` | Asks the portal whether the requester is signed-in staff (`InnoVerifier`) and shows checking / verified / not verified | Customers see a server-confirmed name and role instead of the requester's self-reported name |
| `flutter/pubspec.yaml` | Adds `phosphor_flutter` (MIT) | Icon set for the InnoDesk screens (duotone weight) |
| `res/msi/Package/Resources/` (not in git; filled at build time by `innodesk/scripts/prepare_msi.py`) | `WixUIDialogBmp.bmp` / `WixUIBannerBmp.bmp` from `innodesk/installer/art`; upstream's `preprocess.py` adds the WiX variables | Installer pages show InnoDesk branding instead of WiX's stock bitmaps |
| `src/server/connection.rs` → `handle_voice_call`, `close_voice_call` | When the customer accepts a voice call, the audio stream is started for the call even if the "audio" permission is off; when the call ends it returns to that permission's setting | InnoDesk turns the audio permission off by default (minimum permissions). Upstream only sends audio when it is on, so the technician heard nothing from the customer during calls |
| `flutter/lib/innodesk/inno_live.dart` (Quick Support footer) | "Powered by RustDesk" (`loadPowered`) replaced by an "Open-source licences" link that shows the RustDesk/AGPL notice and links to the licence and source page | Owner request. The copyright and licence notice stays one click away |
| `flutter/lib/desktop/pages/connection_page.dart` → ID `TextField` | For InnoDesk: Segoe UI 14 px, filled, "Enter device ID" hint and 34 px padding | The Navy Desktop kit's 34 px desktop input |
| `flutter/lib/desktop/pages/server_page.dart` → `_InnoConnectionCard` | Accept / Decline / timeout consume the request once (`_submitting`); both commands are disabled after the first | Kit: no repeated actions while submitting |
| App mark (`res/icon.ico`, `res/tray-icon.ico`, `res/*.png`, `flutter/windows/runner/resources/app_icon.ico`, `flutter/assets/icon.png/svg`) | Now from the Navy Desktop kit (`innodesk/branding/navy-kit/assets`) for both editions, through `apply_branding.py` | New app mark supplied with the kit |
| `src/updater.rs` → `check_update`, update loop, `update_new_version` | On Windows, `check_update` calls `innodesk_update::check_update` (InnoDesk's signed channel) instead of RustDesk's GitHub channel; the loop checks every 4 hours instead of daily; `update_new_version` and the re-export of `ensure_verified_update_artifact` are `pub(crate)` | Automatic updates from InnoDesk's own server, signed with InnoDesk's key. Download verification (exact size, SHA-256) and the MSI / exe install steps are upstream's |
| `src/updater/download.rs` → `ensure_verified_update_artifact` | `pub(super)` → `pub(crate)` | Used by `src/innodesk_update.rs` |
| `src/lib.rs` | `pub mod innodesk_update;` | Registers the update module |
| `.github/workflows/innodesk-windows.yml` | `version` input; `INNODESK_UPDATE_URL` / `INNODESK_UPDATE_KEY`; the version is written into `Runner.rc` before the build | Each release has its own version so installed copies can tell it is newer |
