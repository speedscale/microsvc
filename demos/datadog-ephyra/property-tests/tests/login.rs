//! A recorded user logs in only with the exact registered password.

use std::sync::Mutex;

use ephyra::prelude::*;
use ephyra::gens;
use user_service_properties::{login, recorded_logins, write_regression};

#[test]
fn recorded_user_logs_in_only_with_exact_password() {
    let seeds = recorded_logins();
    assert!(!seeds.is_empty(), "no successful logins found in the recording");

    let generator = gens::dependent(gens::pick_from(seeds), |l| {
        (gens::int(0..=l.password.len()), gens::string_len(gens::alphanumeric(), 0..=8))
    });

    // The property runs again for every shrink candidate; the shortest accepted password is the shrunk one.
    let accepted: Mutex<Option<(String, String)>> = Mutex::new(None);
    let config = Config::default().tests(200).name("login_exact_password").no_regressions();
    let report = check(&config, generator, |(l, (cut, suffix))| {
        ephyra::assume!(l.password.is_char_boundary(cut));
        let candidate = format!("{}{}", &l.password[..cut], suffix);
        ephyra::assume!(candidate != l.password);

        let (status, _) = login(&l.user, &candidate);
        if status == 200 {
            let mut best = accepted.lock().unwrap();
            if best.as_ref().map_or(true, |(_, p)| candidate.len() < p.len()) {
                *best = Some((l.user.clone(), candidate));
            }
        }
        TestResult::check(status != 200, "login accepted a password that differs from the registered one")
    });
    if let Some((user, password)) = accepted.lock().unwrap().as_ref() {
        let path = write_regression(user, password);
        eprintln!("shrunk password ({} bytes): {password}\nregression RRPair: {}", password.len(), path.display());
    }
    report.assert_passed();
}
