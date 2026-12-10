# Implement the InnoDesk Windows desktop redesign

Apply the attached Navy Desktop design kit to the existing Flutter applications. Inspect their actual desktop entry points and widget tree, then make the changes in the repository. Return the updated screens, a short list of changed files and the verification results. The kit covers both the technician workspace and the compact customer utility. Use the PNGs for appearance and the existing app for real data and behavior.

## Desktop shell

Preserve the actual Windows title bar, resize borders, drag region, system menu, maximize/restore, DPI behavior and close lifecycle. Browser references draw a title bar to show its relationship to content. The Flutter client draws only the area below it. If the app already uses custom chrome, preserve its platform integration and render exactly one caption. Use the installed Segoe UI font on Windows, with the platform UI font as fallback elsewhere. Do not bundle a proprietary system font.

The main window opens directly to Remote support. Use a 49 logical pixel navy command bar, InnoDesk at left, then Remote support, Settings and About. A thin light-blue underline marks selection. Route the latter two entries to their existing views. Use the same selected-tab treatment across those views. Apply a minimal 29 px status bar at bottom for network readiness, private network and application version. Keep those values bound to the existing service.

## Main window

At a 1080×720 reference size, allow 26 px horizontal content insets, 23 top, and 18 between panels. Put This computer on the left (approximately 41.5% of the available two-pane width) and Connect to a device on the right. Each uses a white inset surface, one-pixel neutral border, 4 px corners and 17–20 px padding. Use an 18 px semibold heading beside one 20 px blue line icon. Display the local ID in 32 px semibold grouped digits, with copy action immediately beside it. Show the real hostname beneath a divider. Put remote ID, access-mode dropdown and Connect on one baseline. Use 34 px desktop controls, labels above them and the customer approval reminder below. Preserve valid saved modes and existing protocol enum values.

The history pane fills remaining height. Render a details list with device name, device ID and OS. Column headings have grey fill and vertical rules. Rows are 39 px at default scaling, with thin separators. Render a small computer icon before the name. Single click selects the row and fills the target ID. Double-click invokes the same connection command once. Enter on the focused selected row is its keyboard equivalent. Filter the local history using the field at top right, matching device names or IDs. Display count after filtering and distinct first-use and no-match messages. Retain current ordering and device identities. Place the empty-state text inside the list rather than removing its frame.

Use LayoutBuilder, Expanded, and a scrolling list. Below 900 logical px reduce margins and allow the connection controls to wrap. At approximately 670 or where text scale requires it, stack the two upper panels and prioritize name and ID in the list. Keep footer and controls reachable on short windows. Any minimum window size must respect the app's existing supported configurations.

## Customer Quick Support

Follow quick-light.png and quick-dark.png at 380×640; allow the source app’s 468×818 window to grow vertically. Place the small InnoDesk desktop icon and title above a navy rule. Show the ID first with a compact copy button. Place readiness on the lower edge of the same pane. Connecting, ready and unavailable have distinct text, independent of color. Show a known cached ID during reconnect only if supported by the service. Disable Copy and show waiting text while the identity is unknown.

Use the three short instructions under Getting connected. Anchor the real call/WhatsApp actions near the bottom and place Close on a separate command strip. Use the existing contact configuration and window-close behavior. Trigger clipboard, contact and exit actions through platform/app handlers and acknowledge failures where they occur.

## Incoming request and session status

Follow request-light.png and request-dark.png at 380×520; allow growth at 380×580 and at larger font scaling. Order the elements as question, requester identity and received time, verification message, session permissions, then command strip. Render session-scoped server verification state accurately. State explicitly when the requested mode includes screen viewing. Describe a files-only request using its actual capabilities. Populate editable permissions from the request and policy. The example selects mouse/keyboard access only. Provide one accessible checkbox per option. The whole label area activates the option once.

Keep Decline and Accept at the bottom right and the live deadline at bottom left. Take the actual expiry time from the pending request. When accepted, declined, cancelled or expired, consume that request exactly once. Replace stale dialogs and prevent repeated actions while submitting. Acceptance sends only authorized, selected permissions. Preserve existing controls for ending a session. Display one active or ended header according to the current lifecycle. Use actual technician name and access mode. Each header image shows two examples for comparison only.

## Visual and asset tokens

| Role | Light | Dark |
| --- | --- | --- |
| Window background | #F4F5F6 | #25272A |
| Pane | #FFFFFF | #202225 |
| Command bar | #203958 | #203958 |
| Heading | #233F61 | #C1D7F2 |
| Body / secondary text | #202327 / #525A62 | #EDEFF2 / #B7BEC7 |
| Panel border | #CDD1D6 | #54585D |
| Row divider | #E3E5E8 | #3C4045 |
| Selected row | #E8F0F9 | #324252 |
| Primary action / label | #235B93 / #FFFFFF | #9AC3F3 / #162738 |
| Availability | #31754C | #8AC9A0 |
| Warning text | #926200 | #EFC975 |

Body 13–14 px, labels 12, status 11–12. Use regular or semibold text. Reserve 29–32 px for device identity. DPI-scale each logical dimension. Use solid fills, restrained 3–4 px control radii and visible system focus. Respect Windows high-contrast colors and increased text size. Keep red for destructive/error semantics and amber for identity warnings.

Copy assets/innodesk.svg and assets/icons to the project using the supplied pubspec fragment. Use the included multi-size .ico in the Windows runner's existing icon resource path if applying the new app mark. Render the glyphs using the project SVG renderer. flutter/desktop_controls.dart includes an adaptable ThemeData factory, SVG glyph, selectable identity with clipboard handling and permission checkbox. Merge these into the existing app theme and localization. Screen fixtures must never become hard-coded production users, IDs, phone numbers, verification states or versions.

## Acceptance

Run flutter analyze, existing tests and the Windows build. Launch both applications. Check empty and populated history, filtering, single- and double-click, Enter activation, clipboard success/failure, invalid target, pending/retry, all three access modes, decline, acceptance, timeout, disconnect and user-initiated stop. Check logical sizes 1000×660 and 1236×843 for technician, 380×640 and 468×818 for customer and 380×520 and 380×580 for approvals. Compare actual app content bounds after excluding system chrome. Exercise 100%, 125% and 150% Windows scaling, keyboard tab order and long technician/device names. Report anything not validated on Windows. The offline HTML is for reviewing UI states and sample interaction only.
