//! InnoDesk managed configuration.
//!
//! InnoDesk is a modified build of RustDesk (AGPL-3.0) maintained by Innobrains Technologies.
//! This module is the single place where InnoDesk's product identity, edition and private server
//! settings are applied. Upstream RustDesk reads the same settings from a `custom.txt` file that
//! must be signed with RustDesk's commercial key; InnoDesk instead compiles its settings in and
//! refuses `custom.txt` altogether (see `load_custom_client` and `read_custom_client` in
//! `common.rs`).
//!
//! Build-time environment variables (read with `option_env!`, so changing one rebuilds):
//!
//! | Variable                  | Values                         | Default         |
//! |---------------------------|--------------------------------|-----------------|
//! | `INNODESK_EDITION`        | `support`, `quick`             | `support`       |
//! | `INNODESK_ENV`            | `development`, `production`    | `development`   |
//! | `INNODESK_ID_SERVER`      | host or host:port of hbbs      | (none)          |
//! | `INNODESK_RELAY_SERVER`   | host or host:port of hbbr      | derived by hbbs |
//! | `INNODESK_SERVER_KEY`     | hbbs public key (`id_ed25519.pub`, base64) | (none) |
//! | `INNODESK_CONFIG_VERSION` | free-form label                | `0`             |
//! | `INNODESK_PORTAL_URL`     | staff portal base URL (https)  | (none: no sign-in or verification) |
//! | `INNODESK_VERIFY_KEY`     | portal's Ed25519 public key (base64) for "verified technician" answers | (none) |
//!
//! Only the server's *public* key is ever compiled in. The private key stays on the server.
//!
//! Production builds refuse to compile without an ID server and key. Development builds without
//! them use a `.invalid` placeholder host (RFC 6761: never resolves), so an unconfigured build
//! cannot fall back to RustDesk's public servers.

use hbb_common::config;

pub const PRODUCT_NAME: &str = "InnoDesk";
/// InnoDesk product version. The RustDesk core version (`crate::VERSION`) is separate and stays
/// as upstream sets it, because peers use it to negotiate protocol features.
pub const INNODESK_VERSION: &str = env_or(option_env!("INNODESK_VERSION"), "1.0.0");
pub const COMPANY_NAME: &str = "Innobrains Technologies";

const fn env_or(value: Option<&'static str>, default: &'static str) -> &'static str {
    match value {
        Some(v) => v,
        None => default,
    }
}

const fn str_eq(a: &str, b: &str) -> bool {
    let (a, b) = (a.as_bytes(), b.as_bytes());
    if a.len() != b.len() {
        return false;
    }
    let mut i = 0;
    while i < a.len() {
        if a[i] != b[i] {
            return false;
        }
        i += 1;
    }
    true
}

pub const EDITION_NAME: &str = env_or(option_env!("INNODESK_EDITION"), "support");
pub const ENVIRONMENT: &str = env_or(option_env!("INNODESK_ENV"), "development");
pub const ID_SERVER: &str = env_or(option_env!("INNODESK_ID_SERVER"), "");
pub const RELAY_SERVER: &str = env_or(option_env!("INNODESK_RELAY_SERVER"), "");
pub const SERVER_KEY: &str = env_or(option_env!("INNODESK_SERVER_KEY"), "");
pub const CONFIG_VERSION: &str = env_or(option_env!("INNODESK_CONFIG_VERSION"), "0");

// Support contact shown in the Quick Support and About screens. Empty values are hidden in the
// UI; nothing is invented. Set as repository variables (INNODESK_SUPPORT_*).
pub const SUPPORT_PHONE: &str = env_or(option_env!("INNODESK_SUPPORT_PHONE"), "");
pub const SUPPORT_EMAIL: &str = env_or(option_env!("INNODESK_SUPPORT_EMAIL"), "");
pub const SUPPORT_WHATSAPP: &str = env_or(option_env!("INNODESK_SUPPORT_WHATSAPP"), "");
pub const SUPPORT_WEBSITE: &str = env_or(option_env!("INNODESK_SUPPORT_WEBSITE"), "");

// Staff portal (Laravel, innodesk/web). The Support app signs staff in and reports sessions there;
// Quick Support asks it whether a connection request comes from a signed-in staff member.
pub const PORTAL_URL: &str = env_or(option_env!("INNODESK_PORTAL_URL"), "");
pub const VERIFY_KEY: &str = env_or(option_env!("INNODESK_VERIFY_KEY"), "");

/// Checks a "verified technician" answer from the portal against the compiled-in public key.
/// Without a compiled-in key nothing is ever shown as verified.
pub fn verify_portal_signature(payload: &str, signature_b64: &str) -> bool {
    use hbb_common::base64::{engine::general_purpose::STANDARD, Engine as _};
    use hbb_common::sodiumoxide::crypto::sign;
    let (Ok(pk), Ok(sig)) = (STANDARD.decode(VERIFY_KEY.trim()), STANDARD.decode(signature_b64.trim()))
    else {
        return false;
    };
    let (Some(pk), Ok(sig)) = (sign::PublicKey::from_slice(&pk), sign::Signature::from_bytes(&sig))
    else {
        return false;
    };
    sign::verify_detached(&sig, payload.as_bytes(), &pk)
}

/// Used as the ID server when none was configured at build time. Never resolves.
pub const UNCONFIGURED_SERVER: &str = "innodesk-server-not-configured.invalid";

const IS_QUICK_SUPPORT: bool = str_eq(EDITION_NAME, "quick");
const IS_PRODUCTION: bool = str_eq(ENVIRONMENT, "production");

const _: () = assert!(
    IS_QUICK_SUPPORT || str_eq(EDITION_NAME, "support"),
    "INNODESK_EDITION must be `support` or `quick`"
);
const _: () = assert!(
    IS_PRODUCTION || str_eq(ENVIRONMENT, "development"),
    "INNODESK_ENV must be `development` or `production`"
);
const _: () = assert!(
    !IS_PRODUCTION || (!ID_SERVER.is_empty() && !SERVER_KEY.is_empty()),
    "production builds need INNODESK_ID_SERVER and INNODESK_SERVER_KEY"
);

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Edition {
    /// Installed application for Innobrains support staff: connects out and receives.
    Support,
    /// Portable application for customers: receive-only, enforced by `conn-type=incoming`,
    /// which upstream checks in the connection code (`client.rs`), not only in the UI.
    QuickSupport,
}

#[inline]
pub const fn edition() -> Edition {
    if IS_QUICK_SUPPORT {
        Edition::QuickSupport
    } else {
        Edition::Support
    }
}

#[inline]
pub const fn is_production() -> bool {
    IS_PRODUCTION
}

#[inline]
pub const fn is_server_configured() -> bool {
    !ID_SERVER.is_empty() && !SERVER_KEY.is_empty()
}

/// Internal application name. Upstream derives the config directory, Windows service name, IPC
/// pipe names and the uninstall registry key from it, so each edition gets its own and neither
/// collides with an installed RustDesk. User-facing titles come from the Flutter UI.
#[inline]
pub const fn app_name() -> &'static str {
    match edition() {
        Edition::Support => "InnoDesk",
        Edition::QuickSupport => "InnoDeskQS",
    }
}

/// Product name shown to people: window titles and UI text. Differs from `app_name()` only for
/// Quick Support, whose internal name has no space.
#[inline]
pub const fn display_name() -> &'static str {
    match edition() {
        Edition::Support => "InnoDesk",
        Edition::QuickSupport => "InnoDesk Quick Support",
    }
}

/// Returns the ID server the client uses. Never empty and never a RustDesk public server.
pub fn id_server() -> &'static str {
    if ID_SERVER.is_empty() {
        UNCONFIGURED_SERVER
    } else {
        ID_SERVER
    }
}

fn insert(map: &std::sync::RwLock<std::collections::HashMap<String, String>>, k: &str, v: &str) {
    map.write().unwrap().insert(k.to_owned(), v.to_owned());
}

/// Applies InnoDesk's identity and settings. Called at startup in place of upstream's
/// `custom.txt` loader; safe to call more than once.
pub fn apply() {
    *config::APP_NAME.write().unwrap() = app_name().to_owned();

    // Hard settings: fixed for the life of the process, not stored in the user's config.
    let hard = &config::HARD_SETTINGS;
    // RustDesk Server OSS has no account or address-book API; InnoDesk ships its own address book.
    insert(hard, "disable-account", "Y");
    insert(hard, "disable-ab", "Y");
    if edition() == Edition::QuickSupport {
        insert(hard, "conn-type", "incoming");
        // Quick Support runs portable; it never installs a service on a customer's PC.
        insert(hard, "disable-installation", "Y");
    }

    // Built-in settings.
    let builtin = &config::BUILTIN_SETTINGS;
    // No calls to an HTTP API server: OSS has none on 21114 and InnoDesk's portal is separate.
    insert(builtin, "register-device", "N");
    // The WebSocket ports 21118/21119 stay closed on the InnoDesk server.
    insert(builtin, "hide-websocket-settings", "Y");
    insert(builtin, "hide-help-cards", "Y");
    if is_production() {
        insert(builtin, "hide-server-settings", "Y");
    }

    // Private server. In production it overrides whatever the user's config says, and
    // `Config::set_option` refuses to store a value for an overridden key. In development it is
    // only the default, so testers can point a build at a LAN test server.
    // Each lazy_static is its own type, so deref both to the common lock type.
    let server_map: &std::sync::RwLock<std::collections::HashMap<String, String>> =
        if is_production() {
            &*config::OVERWRITE_SETTINGS
        } else {
            &*config::DEFAULT_SETTINGS
        };
    insert(server_map, "custom-rendezvous-server", id_server());
    insert(server_map, "relay-server", RELAY_SERVER);
    insert(server_map, "key", SERVER_KEY);
    insert(server_map, "api-server", "");

    // Security defaults (section 12/23 of the InnoDesk spec): interactive approval only,
    // minimum permissions. The customer can still grant a permission during a session.
    let defaults = &config::DEFAULT_SETTINGS;
    for (k, v) in [
        ("approve-mode", "click"),
        ("enable-clipboard", "N"),
        ("enable-file-transfer", "N"),
        ("enable-audio", "N"),
        // Camera viewing is a separate connection the customer must accept in the request
        // window ("wants to view this computer's camera"); refusing it outright broke the feature.
        ("enable-camera", "Y"),
        ("enable-terminal", "N"),
        ("enable-tunnel", "N"),
        ("enable-remote-restart", "N"),
        ("enable-record-session", "N"),
        ("enable-block-input", "N"),
        ("enable-remote-printer", "N"),
        ("enable-lan-discovery", "N"),
        ("allow-remote-config-modification", "N"),
        ("direct-server", "N"),
    ] {
        insert(defaults, k, v);
    }
    insert(&config::DEFAULT_LOCAL_SETTINGS, "enable-check-update", "N");

    // Automatic updates through InnoDesk's signed channel (src/innodesk_update.rs) for installed
    // Support copies. Quick Support is portable and never updates itself.
    insert(
        defaults,
        "allow-auto-update",
        if edition() == Edition::Support { "Y" } else { "N" },
    );

    // Remote view fits the session window by default. Upstream opens desktop sessions at 1:1
    // ("original"), so a remote screen as large as the local one pans with every mouse move unless
    // the window is full screen. Staff can still pick "Original" per device in the session toolbar.
    insert(&config::DEFAULT_DISPLAY_SETTINGS, config::keys::OPTION_VIEW_STYLE, "adaptive");

    if edition() == Edition::QuickSupport {
        // Not changeable on a customer's machine: no unattended access, no direct IP access,
        // no remote shell or tunnels, no remote reconfiguration.
        let overwrite = &config::OVERWRITE_SETTINGS;
        for (k, v) in [
            ("approve-mode", "click"),
            ("direct-server", "N"),
            ("enable-terminal", "N"),
            ("enable-tunnel", "N"),
            ("allow-remote-config-modification", "N"),
        ] {
            insert(overwrite, k, v);
        }
    }

    hbb_common::log::info!(
        "{} {} ({:?}, {}), config {}, server {}",
        PRODUCT_NAME,
        crate::VERSION,
        edition(),
        ENVIRONMENT,
        CONFIG_VERSION,
        if is_server_configured() { "configured" } else { "NOT configured" },
    );
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn unconfigured_server_never_resolves() {
        assert!(UNCONFIGURED_SERVER.ends_with(".invalid"));
        assert!(!id_server().is_empty());
        assert!(!id_server().contains("rustdesk.com"));
    }

    #[test]
    fn app_names_do_not_collide_with_rustdesk() {
        assert_ne!(app_name(), "RustDesk");
        assert!(!app_name().contains(' '));
    }

    #[test]
    fn str_eq_works() {
        assert!(str_eq("quick", "quick"));
        assert!(!str_eq("quick", "quic"));
        assert!(!str_eq("quick", "quack"));
    }
}
