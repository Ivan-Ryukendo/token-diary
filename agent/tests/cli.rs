use std::process::Command;

#[test]
fn status_prints_stub() {
    let out = Command::new(env!("CARGO_BIN_EXE_token-diary"))
        .arg("status")
        .output()
        .unwrap();
    assert!(out.status.success());
    let text = String::from_utf8(out.stdout).unwrap();
    assert_eq!(
        text.trim(),
        format!("token-diary {}: not paired", env!("CARGO_PKG_VERSION"))
    );
}
