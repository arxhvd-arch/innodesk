# InnoDesk implementation plan

InnoDesk is a branded, Windows-only build of RustDesk for Innobrains Technologies' support work.
It comes in two editions built from one codebase:

- **InnoDesk Support:** installed by staff.
- **InnoDesk Quick Support:** a portable, receive-only app for customers.

The server is unmodified RustDesk Server OSS, self-hosted.

This document is the working plan. Status is updated as phases complete.

## Ground rules

- **Upstream does the remote-desktop work.** Capture, codecs, NAT traversal, relay, encryption and
  consent dialogs come from RustDesk. InnoDesk changes product identity, configuration, policy
  and the user interface. It doesn't change the protocol or the cryptography.
- **Customizations are isolated so upstream security fixes keep merging cleanly:**
  - InnoDesk-only Rust lives in `src/innodesk.rs`.
  - Everything else InnoDesk-only lives under `innodesk/`.
  - Every edit to an upstream file is marked `InnoDesk:` and listed in
    [UPSTREAM_CHANGES.md](UPSTREAM_CHANGES.md).
- **No fake functionality.** Every status, statistic and button reflects a real upstream
  capability. Where upstream lacks something, the control is omitted and the gap is documented.

## Repository layout

The repository root must stay the RustDesk source tree, because `build.py`, the Flutter project
and the CI all depend on that layout. InnoDesk material therefore lives in one folder:

| Path | Contents |
|---|---|
| `src/innodesk.rs` | Compiled-in identity, edition, private server, security defaults |
| `innodesk/branding/` | SVG masters, ICO/PNG exports, installer graphics |
| `innodesk/server/` | Docker Compose deployment for hbbs/hbbr, with scripts |
| `innodesk/scripts/` | Environment check, build and packaging, release verification |
| `innodesk/docs/` | Plan, baseline, architecture, deployment, security, licensing, guides |
| `.github/workflows/innodesk-*.yml` | Windows x64 build (manual trigger) |
| `.github/upstream-workflows/` | Upstream CI, parked so it never runs |

The optional Laravel management portal (phase 7) will be a separate repository.

## Phases

| # | Phase | Status |
|---|---|---|
| 1 | Foundation: pin upstream, CI build, baseline, test server kit | Baseline build done. Two-PC test pending |
| 2 | Branding and UI: identity, design system, dashboard, consent dialog, toolbar, settings, address book, history, themes | Not started |
| 3 | Private infrastructure: hbbs/hbbr deployment, key verification, no public fallback | Client side done. Server kit next. Deployment needs VPS access |
| 4 | Editions: Support / Quick Support, receive-only enforcement, consent, permissions | Policy layer done. UI split pending |
| 5 | Packaging: installer, portable exe, version info, icons, signed updates | Not started |
| 6 | Testing and hardening on real Windows machines | Not started |
| 7 | Optional Laravel management portal | After phase 6 |

## Key technical decisions

1. **Settings are compiled in.** Upstream configures custom clients with `custom.txt`, which must
   be signed with RustDesk's commercial key. InnoDesk doesn't use that mechanism. It refuses
   `custom.txt` entirely and populates the same internal setting tables from `src/innodesk.rs`.
   The server, public key, edition and environment come from build-time variables.
2. **No public fallback.** The following routes to another server are all closed:
   - the `rs-ny.rustdesk.com` default
   - `id@public` and `id@server` peer IDs
   - server settings read from the exe file name
   - RustDesk's update service

   An unconfigured development build points at a `.invalid` host that can never resolve.
3. **Receive-only Quick Support** uses upstream's `conn-type=incoming` hard setting.
   `client.rs` refuses outgoing connections in that mode, so the restriction is enforced in the
   connection code, not by hiding a button.
4. **Consent first.**
   - Approval mode is forced to `click` in Quick Support and is the default in Support, so there
     is no unattended access in v1.
   - Clipboard, file transfer, audio, terminal, tunnel, restart, recording and remote printer
     default to off. The customer grants them per session.
5. **Separate identities per edition.** The app names `InnoDesk` and `InnoDeskQS` give each
   edition its own config folder, service name and IPC pipes. Neither collides with an installed
   RustDesk.
6. **Builds run on GitHub Actions.** The dev PC has too little disk space for the roughly 40 GB
   that a native build needs. The CI uses upstream's exact pins: Flutter 3.24.5 with RustDesk's
   patched engine, Rust 1.75, LLVM 15.0.6 and vcpkg `9e593bb1`.

## Prerequisites still needed from Innobrains

- **Server:** VPS access approval, DNS records (`remote.innobrains.pk` and similar), and an
  approved maintenance window.
- **Company details:** website, support phone, support email and WhatsApp for the About page
  and the Quick Support screens.
- **Code signing:** a certificate (OV or EV) when one is purchased. Until then, builds are unsigned
  and are labelled as unsigned.
- **Test machines:** two or more Windows 10/11 PCs on different networks.
