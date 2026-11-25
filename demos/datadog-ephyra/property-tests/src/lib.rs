//! Seeds property tests from proxymock recordings and writes failures back as RRPairs.

use std::fs;
use std::path::{Path, PathBuf};
use std::time::{SystemTime, UNIX_EPOCH};

/// A successful login captured in the recording.
#[derive(Clone, Debug, PartialEq)]
pub struct RecordedLogin {
    pub user: String,
    pub password: String,
}

pub fn recording_dir() -> PathBuf {
    match std::env::var("RECORDING_DIR") {
        Ok(dir) => PathBuf::from(dir),
        Err(_) => Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("../../../backend/user-service/proxymock/recorded-datadog-demo"),
    }
}

pub fn sut_url() -> String {
    std::env::var("SUT_URL").unwrap_or_else(|_| "http://localhost:18080".to_string())
}

/// Fenced blocks that follow `heading` and precede the next `### ` heading.
fn blocks_after<'a>(md: &'a str, heading: &str) -> Vec<&'a str> {
    let Some(start) = md.find(heading) else { return Vec::new() };
    let section = &md[start + heading.len()..];
    let section = &section[..section.find("\n### ").unwrap_or(section.len())];
    section
        .split("```")
        .skip(1)
        .step_by(2)
        .map(|b| b.split_once('\n').map_or("", |(_, rest)| rest))
        .collect()
}

/// Successful inbound logins from the recording's `localhost` RRPairs.
pub fn recorded_logins() -> Vec<RecordedLogin> {
    let dir = recording_dir().join("localhost");
    let mut out = Vec::new();
    let entries = fs::read_dir(&dir).unwrap_or_else(|e| panic!("read {}: {e}", dir.display()));
    for entry in entries.flatten() {
        let Ok(md) = fs::read_to_string(entry.path()) else { continue };
        let req = blocks_after(&md, "### REQUEST ###");
        let res = blocks_after(&md, "### RESPONSE ###");
        let (Some(head), Some(body), Some(status)) = (req.first(), req.get(1), res.first()) else { continue };
        if !head.starts_with("POST ") || !head.lines().next().unwrap_or("").contains("/api/users/login") {
            continue;
        }
        if !status.starts_with("HTTP/1.1 200") {
            continue;
        }
        let Ok(json) = serde_json::from_str::<serde_json::Value>(body) else { continue };
        if let (Some(user), Some(password)) = (json["usernameOrEmail"].as_str(), json["password"].as_str()) {
            let login = RecordedLogin { user: user.to_string(), password: password.to_string() };
            if !out.contains(&login) {
                out.push(login);
            }
        }
    }
    out
}

/// POSTs a login and returns the status code and body.
pub fn login(user: &str, password: &str) -> (u16, String) {
    let body = serde_json::json!({ "usernameOrEmail": user, "password": password });
    let result = ureq::post(&format!("{}/api/users/login", sut_url()))
        .timeout(std::time::Duration::from_secs(10))
        .set("Content-Type", "application/json")
        .send_string(&body.to_string());
    match result {
        Ok(r) => (r.status(), r.into_string().unwrap_or_default()),
        Err(ureq::Error::Status(code, r)) => (code, r.into_string().unwrap_or_default()),
        Err(e) => panic!("login request failed: {e}"),
    }
}

fn b64(bytes: &[u8]) -> String {
    const T: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::new();
    for chunk in bytes.chunks(3) {
        let n = chunk.iter().enumerate().fold(0u32, |n, (i, b)| n | u32::from(*b) << (16 - 8 * i));
        for i in 0..4 {
            if i <= chunk.len() {
                out.push(T[(n >> (18 - 6 * i) & 63) as usize] as char);
            } else {
                out.push('=');
            }
        }
    }
    out
}

/// First successful login RRPair in the recording; the regression reuses its envelope.
fn login_template() -> String {
    let dir = recording_dir().join("localhost");
    let mut paths: Vec<_> = fs::read_dir(&dir).expect("read recording").flatten().map(|e| e.path()).collect();
    paths.sort();
    for path in paths {
        let Ok(md) = fs::read_to_string(&path) else { continue };
        if md.contains("POST http://localhost:18080/api/users/login") && md.contains("HTTP/1.1 200") {
            return md;
        }
    }
    panic!("no successful login RRPair in {}", dir.display());
}

/// Writes a failing login as an inbound RRPair whose recorded response is the expected 401,
/// so `proxymock replay` fails until the bug is fixed. Built from a recorded login so the
/// RRPair carries everything proxymock needs.
pub fn write_regression(user: &str, password: &str) -> PathBuf {
    let dir = recording_dir().parent().unwrap().join("regressions-ephyra/localhost");
    fs::create_dir_all(&dir).expect("create regressions dir");
    let tpl = login_template();
    let now = SystemTime::now().duration_since(UNIX_EPOCH).unwrap();
    let ts = format!("{}.{:06}Z", iso8601(now.as_secs()).trim_end_matches('Z'), now.subsec_micros());
    let uuid_bytes: [u8; 16] = std::array::from_fn(|i| ((now.as_nanos() >> (i * 5)) as u8) ^ (i as u8).wrapping_mul(31));
    let uuid_hex: String = uuid_bytes.iter().map(|b| format!("{b:02x}")).collect();
    let uuid = format!("{}-{}-4{}-8{}-{}", &uuid_hex[..8], &uuid_hex[8..12], &uuid_hex[13..16], &uuid_hex[17..20], &uuid_hex[20..32]);

    let req_body = serde_json::to_string_pretty(&serde_json::json!({ "usernameOrEmail": user, "password": password })).unwrap();
    let compact = serde_json::json!({ "password": password, "usernameOrEmail": user }).to_string();

    let (req_part, rest) = tpl.split_once("### RESPONSE ###").unwrap();
    let (head, _) = req_part.split_once("```json").unwrap();
    let req_part = format!("{head}```json\n{req_body}\n```\n\n");
    let (_, after_res) = rest.split_once("### SIGNATURE ###").unwrap();
    let (sig, meta) = after_res.split_once("### METADATA ###").unwrap();
    let sig = sig
        .lines()
        .map(|l| if l.starts_with("http:requestBodyJSON is ") { format!("http:requestBodyJSON is {compact}") } else { l.to_string() })
        .collect::<Vec<_>>()
        .join("\n");

    let (meta_md, internal) = meta.split_once("### INTERNAL - DO NOT MODIFY ###").unwrap();
    let meta_md = meta_md
        .lines()
        .filter(|l| !l.starts_with("duration:") && !l.starts_with("elapsed:"))
        .map(|l| {
            if l.starts_with("uuid: ") { format!("uuid: {uuid}") } else if l.starts_with("ts: ") { format!("ts: {ts}") } else { l.to_string() }
        })
        .collect::<Vec<_>>()
        .join("\n");
    let json_line = internal.lines().find_map(|l| l.strip_prefix("json: ")).unwrap();
    let mut j: serde_json::Value = serde_json::from_str(json_line).unwrap();
    j["ts"] = ts.clone().into();
    j["uuid"] = b64(&uuid_bytes).into();
    j["status"] = "401".into();
    j["http"]["res"]["statusCode"] = 401.into();
    j["http"]["res"]["statusMessage"] = "401 Unauthorized".into();
    j["signature"]["http:requestBodyJSON"] = b64(compact.as_bytes()).into();
    j["tags"]["source"] = "ephyra".into();
    j["netinfo"]["startTime"] = ts.clone().into();

    let md = format!(
        "{req_part}### RESPONSE ###\n```\nHTTP/1.1 401 Unauthorized\nContent-Type: application/json; charset=utf-8\n```\n\n```json\n{{\n  \"success\": false,\n  \"message\": \"Invalid credentials\"\n}}\n```\n\n### SIGNATURE ###{sig}### METADATA ###{meta_md}### INTERNAL - DO NOT MODIFY ###\n```\njson: {j}\n```\n<!-- speedscale rrpair markdown v2.1 -->\n"
    );
    let path = dir.join(format!("{}.md", ts.replace(':', "-").replace('T', "_")));
    fs::write(&path, md).expect("write regression rrpair");
    path
}

fn iso8601(secs: u64) -> String {
    let days = (secs / 86_400) as i64;
    let rem = secs % 86_400;
    // Civil-from-days (Howard Hinnant).
    let z = days + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1_460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = yoe + era * 400 + i64::from(m <= 2);
    format!("{y:04}-{m:02}-{d:02}T{:02}:{:02}:{:02}Z", rem / 3_600, rem % 3_600 / 60, rem % 60)
}
