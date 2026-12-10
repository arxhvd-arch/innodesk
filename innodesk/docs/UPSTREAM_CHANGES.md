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
