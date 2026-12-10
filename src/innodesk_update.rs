//! InnoDesk automatic updates (Support edition, installed copies).
//!
//! Replaces RustDesk's update channel, which points at RustDesk's GitHub releases and keys.
//! The service checks `INNODESK_UPDATE_URL` (default `https://innodesk.innobrains.pk/updates/`)
//! shortly after start and then every [`CHECK_INTERVAL`] while no session is active:
//!
//! 1. Download `innodesk-support.json` and `innodesk-support.json.sig`.
//! 2. Verify the Ed25519 signature over `"InnoDesk update metadata v1\n" + json` with the public
//!    key compiled in from `INNODESK_UPDATE_KEY`. No key: updates are off (nothing unsigned is
//!    ever installed).
//! 3. If the signed version is newer than this build, download the artifact for this install type
//!    (MSI or exe) from the same base URL, check its exact size and SHA-256 (upstream's verified
//!    download), and install it with upstream's verified MSI / exe update path - only when no
//!    session is active.
//!
//! Quick Support is a portable tool and is not updated in place: customers download the current
//! version from the website each time.
//!
//! Publishing side: `innodesk/tools/publish_update.py`.

use hbb_common::{
    anyhow::{anyhow, Context},
    base64::{engine::general_purpose::STANDARD, Engine as _},
    bail,
    config,
    log,
    sodiumoxide::crypto::sign,
    ResultType,
};
use base::config::keys;
use serde_derive::Deserialize;
use std::{io::Read, path::PathBuf, time::Duration};

const fn env_or(value: Option<&'static str>, default: &'static str) -> &'static str {
    match value {
        Some(v) => v,
        None => default,
    }
}

const DEFAULT_UPDATE_URL: &str = "https://innodesk.innobrains.pk/updates/";
const UPDATE_URL_SETTING: &str = env_or(option_env!("INNODESK_UPDATE_URL"), "");

/// Update location (HTTPS, ends with '/'). An empty repository variable means the default.
pub fn update_url() -> &'static str {
    let v = UPDATE_URL_SETTING.trim();
    if v.starts_with("https://") && v.ends_with('/') {
        v
    } else {
        DEFAULT_UPDATE_URL
    }
}
pub const UPDATE_KEY: &str = env_or(option_env!("INNODESK_UPDATE_KEY"), "");

/// How often an installed copy looks for a new version (while no session is active).
pub const CHECK_INTERVAL: Duration = Duration::from_secs(60 * 60 * 4);

const SIGNATURE_CONTEXT: &[u8] = b"InnoDesk update metadata v1\n";
const METADATA_FILE: &str = "innodesk-support.json";
const MAX_METADATA_BYTES: u64 = 64 * 1024;
const MAX_ARTIFACT_BYTES: u64 = 512 * 1024 * 1024;
const HTTP_TIMEOUT: Duration = Duration::from_secs(30);

#[derive(Deserialize)]
struct Metadata {
    schema: u32,
    app: String,
    edition: String,
    version: String,
    artifacts: Vec<Artifact>,
}

#[derive(Deserialize)]
struct Artifact {
    format: String,
    file_name: String,
    url: String,
    size: u64,
    sha256: String,
}

pub fn is_configured() -> bool {
    !UPDATE_KEY.trim().is_empty()
        && crate::innodesk::edition() == crate::innodesk::Edition::Support
}

fn fetch(url: &str) -> ResultType<Vec<u8>> {
    let client = crate::hbbs_http::create_http_client_with_url_strict(url)?;
    let response = client.get(url).timeout(HTTP_TIMEOUT).send()?;
    if !response.status().is_success() {
        bail!("{} returned {}", url, response.status());
    }
    let mut bytes = Vec::new();
    response
        .take(MAX_METADATA_BYTES + 1)
        .read_to_end(&mut bytes)?;
    if bytes.len() as u64 > MAX_METADATA_BYTES {
        bail!("{} is larger than {} bytes", url, MAX_METADATA_BYTES);
    }
    Ok(bytes)
}

fn verify_signature(metadata: &[u8], signature_b64: &[u8]) -> ResultType<()> {
    let pk = STANDARD
        .decode(UPDATE_KEY.trim())
        .context("invalid INNODESK_UPDATE_KEY")?;
    let pk = sign::PublicKey::from_slice(&pk).ok_or_else(|| anyhow!("invalid update key"))?;
    let sig = STANDARD
        .decode(String::from_utf8_lossy(signature_b64).trim())
        .context("invalid update signature encoding")?;
    let sig =
        sign::Signature::from_bytes(&sig).map_err(|_| anyhow!("invalid update signature"))?;
    let mut signed = SIGNATURE_CONTEXT.to_vec();
    signed.extend_from_slice(metadata);
    if !sign::verify_detached(&sig, &signed, &pk) {
        bail!("update metadata signature does not match");
    }
    Ok(())
}

fn parse_version(v: &str) -> Option<Vec<u64>> {
    let parts: Option<Vec<u64>> = v.trim().split('.').map(|p| p.parse().ok()).collect();
    parts.filter(|p| !p.is_empty() && p.len() <= 4)
}

/// True when `candidate` is a strictly newer dotted version than `current`.
pub fn is_newer(candidate: &str, current: &str) -> bool {
    match (parse_version(candidate), parse_version(current)) {
        (Some(mut a), Some(mut b)) => {
            let n = a.len().max(b.len());
            a.resize(n, 0);
            b.resize(n, 0);
            a > b
        }
        _ => false,
    }
}

fn is_plain_file_name(name: &str) -> bool {
    !name.is_empty()
        && name.len() <= 128
        && name
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | '.'))
        && !name.starts_with('.')
        && (name.ends_with(".msi") || name.ends_with(".exe"))
}

fn validate_artifact(a: &Artifact) -> ResultType<()> {
    if !is_plain_file_name(&a.file_name) {
        bail!("update file name not allowed: {}", a.file_name);
    }
    if a.url != format!("{}{}", update_url(), a.file_name) {
        bail!("update URL outside the InnoDesk update location: {}", a.url);
    }
    if a.sha256.len() != 64 || !a.sha256.chars().all(|c| c.is_ascii_hexdigit()) {
        bail!("invalid update SHA-256");
    }
    if a.size == 0 || a.size > MAX_ARTIFACT_BYTES {
        bail!("invalid update size {}", a.size);
    }
    Ok(())
}

fn download_path(file_name: &str) -> ResultType<PathBuf> {
    let dir = std::env::temp_dir().join("InnoDeskUpdate");
    std::fs::create_dir_all(&dir)?;
    Ok(dir.join(file_name))
}

/// Called from upstream's update loop (src/updater.rs) on Windows.
pub fn check_update(manually: bool) -> ResultType<()> {
    if !is_configured() {
        log::debug!("InnoDesk updates are not configured in this build");
        return Ok(());
    }
    if !(manually || config::Config::get_bool_option(keys::OPTION_ALLOW_AUTO_UPDATE)) {
        return Ok(());
    }
    #[cfg(target_os = "windows")]
    let update_msi = crate::platform::is_msi_installed()?;
    #[cfg(not(target_os = "windows"))]
    let update_msi = false;

    let meta_url = format!("{}{}", update_url(), METADATA_FILE);
    let metadata = fetch(&meta_url)?;
    let signature = fetch(&format!("{}.sig", meta_url))?;
    verify_signature(&metadata, &signature)?;
    let meta: Metadata =
        serde_json::from_slice(&metadata).context("invalid update metadata JSON")?;
    if meta.schema != 1 || meta.app != "InnoDesk" || meta.edition != "support" {
        bail!("update metadata is not for InnoDesk Support (schema {})", meta.schema);
    }
    if !is_newer(&meta.version, crate::innodesk::INNODESK_VERSION) {
        log::info!(
            "InnoDesk is up to date ({}; published {})",
            crate::innodesk::INNODESK_VERSION,
            meta.version
        );
        return Ok(());
    }
    let format = if update_msi { "msi" } else { "exe" };
    let artifact = meta
        .artifacts
        .iter()
        .find(|a| a.format == format)
        .ok_or_else(|| anyhow!("no {} artifact for version {}", format, meta.version))?;
    validate_artifact(artifact)?;
    log::info!(
        "InnoDesk {} is available (installed {}), downloading {}",
        meta.version,
        crate::innodesk::INNODESK_VERSION,
        artifact.file_name
    );
    let path = download_path(&artifact.file_name)?;
    crate::updater::ensure_verified_update_artifact(
        &artifact.url,
        &path,
        artifact.size,
        &artifact.sha256,
    )?;
    if !crate::updater::has_no_active_conns() {
        log::info!("InnoDesk update downloaded; waiting until no session is active");
        return Ok(());
    }
    #[cfg(target_os = "windows")]
    crate::updater::update_new_version(update_msi, &meta.version, &path, &artifact.sha256);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn versions() {
        assert!(is_newer("1.0.1", "1.0.0"));
        assert!(is_newer("1.1", "1.0.9"));
        assert!(is_newer("2.0.0", "1.99.99"));
        assert!(!is_newer("1.0.0", "1.0.0"));
        assert!(!is_newer("1.0", "1.0.0"));
        assert!(!is_newer("0.9.9", "1.0.0"));
        assert!(!is_newer("1.0.x", "1.0.0"));
    }

    #[test]
    fn file_names() {
        assert!(is_plain_file_name("InnoDesk-Support-1.0.1-x64.msi"));
        assert!(!is_plain_file_name("../InnoDesk.msi"));
        assert!(!is_plain_file_name("InnoDesk.bat"));
        assert!(!is_plain_file_name("a b.exe"));
    }
}
