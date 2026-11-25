//! Control for `login.rs`: the same property and budget with and without seeds from the recording.
//! Prints one `RESULT` line per arm. Meant to be run by `run-control.sh`, which resets the mock per run.

use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::Mutex;

use ephyra::gens;
use ephyra::prelude::*;
use user_service_properties::{login, recorded_logins};

const USER: &str = "maria.lopez";

struct Outcome {
    logins: AtomicUsize,
    first_accept: Mutex<Option<usize>>,
    shortest_accepted: Mutex<Option<usize>>,
}

fn arm<G: Gen + 'static>(name: &str, generator: G, candidate: impl Fn(&G::Value) -> Option<String> + Send + Sync)
where
    G::Value: Clone + std::fmt::Debug + Send + Sync + 'static,
{
    let o = Outcome { logins: AtomicUsize::new(0), first_accept: Mutex::new(None), shortest_accepted: Mutex::new(None) };
    let seed = std::env::var("EPHYRA_SEED").unwrap_or_default();
    let config = Config::default().tests(200).name("control").no_regressions();
    let report = check(&config, generator, |v| {
        let Some(pw) = candidate(&v) else { return TestResult::discard("not applicable") };
        let n = o.logins.fetch_add(1, Ordering::SeqCst) + 1;
        let (status, _) = login(USER, &pw);
        if status == 200 {
            o.first_accept.lock().unwrap().get_or_insert(n);
            let mut s = o.shortest_accepted.lock().unwrap();
            *s = Some(s.map_or(pw.len(), |m| m.min(pw.len())));
        }
        TestResult::check(status != 200, "accepted")
    });
    let first = *o.first_accept.lock().unwrap();
    let shrunk = *o.shortest_accepted.lock().unwrap();
    println!(
        "RESULT arm={name} seed={seed} found={} tests_to_first_failure={} shrunk_len={} logins_sent={}",
        if report.passed() { "no" } else { "yes" },
        first.map_or("-".into(), |n| n.to_string()),
        shrunk.map_or("-".into(), |n| n.to_string()),
        o.logins.load(Ordering::SeqCst),
    );
}

#[test]
fn seeded() {
    let seeds = recorded_logins();
    let g = gens::dependent(gens::pick_from(seeds), |l| {
        (gens::int(0..=l.password.len()), gens::string_len(gens::alphanumeric(), 0..=8))
    });
    arm("seeded", g, |(l, (cut, suffix))| {
        if !l.password.is_char_boundary(*cut) {
            return None;
        }
        let c = format!("{}{}", &l.password[..*cut], suffix);
        (c != l.password).then_some(c)
    });
}

#[test]
fn unseeded_any_char() {
    arm("unseeded-char", gens::string_len(gens::char(), 0..=100), |s| Some(s.clone()));
}

#[test]
fn unseeded_alphanumeric() {
    arm("unseeded-alnum", gens::string_len(gens::alphanumeric(), 0..=100), |s| Some(s.clone()));
}
