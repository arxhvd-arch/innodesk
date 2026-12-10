# Upstream baseline

## Pinned versions

| Component | Version | Commit |
|---|---|---|
| RustDesk client | 1.5.5 | `c8fcee54fa301850cbe22190e0c2dc38ba4f67bf` |
| `libs/hbb_common` submodule | (pinned by 1.5.5) | `4aa4ed26519b15ede45ca3fa5b955c687b4cd3ae` |
| RustDesk Server OSS | 1.1.16 | `73523b31cfd25d77dee862e6fc9f5e1fb5e485ef` |

Both were the latest stable tags on 2026-12-10.

The branch `upstream-1.5.5` holds the untouched upstream tree. The `upstream` git remote points to
`rustdesk/rustdesk` and fetches `master` only, for comparing against future releases.

## Toolchain (from upstream's 1.5.5 CI, Windows x64)

| Tool | Version |
|---|---|
| Flutter | 3.24.5, with RustDesk's patched `windows-x64-release` engine (SHA-256 `ec8cabf3…036e`) and the dropdown-menu patch |
| Flutter used for the bridge generator | 3.22.3 |
| Rust | 1.75 (MSVC) |
| LLVM / Clang | 15.0.6 |
| vcpkg | commit `9e593bb18ea69cc5095e012465dcd675a822ed0d`, triplet `x64-windows-static` |
| flutter_rust_bridge_codegen | 1.80.1 |
| cargo-expand | 1.0.95 |
| Runner | `windows-2022` |

Flutter 3.44.9, which is installed on the dev PC, is what upstream uses only for its arm64
Windows and macOS builds. Building x64 with it would need upstream's 3.44 source patches, so the
InnoDesk CI uses 3.24.5 to match upstream's x64 release.

## Baseline build (unmodified upstream)

- **Workflow run:** https://github.com/arxhvd-arch/innodesk/actions/runs/48532211153 (2026-12-10)
- **Commit:** `4d10f21a4`, which is upstream 1.5.5 plus CI files only
- **Result:** success
- **Duration:** about 67 minutes for the Windows job, about 7 minutes for the bridge job, with an
  empty vcpkg cache

| Artifact | Size | SHA-256 |
|---|---|---|
| `rustdesk-1.5.5-x86_64.exe` (self-extracting portable) | 26,240,000 B | `406ddc9adce7205db8c31c1f9ed4e6a10391044d74d7b2479c2c5f24217df648` |
| `rustdesk-1.5.5-x86_64.msi` | 26,805,933 B | `016fbce9dc88528f5007e709d9393c9f65050dcaf933dc92baa2cab1a150d9e3` |

These artifacts are unsigned.

## Functional baseline test

**Status: not yet run.** It needs two Windows PCs.

1. Download `rustdesk-1.5.5-x86_64.exe` from the run above on PC A and PC B.
2. Run the exe on both PCs. Each shows an ID registered with RustDesk's public server. This test
   only checks that the build works. InnoDesk builds never use RustDesk's public server.
3. From PC A, connect to PC B's ID. Confirm all of the following:
   - PC B shows an accept prompt.
   - The screen is displayed.
   - Mouse and keyboard control work.
   - Disconnect works from both sides.
4. Record the results below, with Windows versions and networks.

| Date | PC A | PC B | Network | Result | Notes |
|---|---|---|---|---|---|
| | | | | | |
