//! The program as a person runs it.

use std::process::{Command, Output};

fn run(args: &[&str]) -> Output {
    Command::new(env!("CARGO_BIN_EXE_@SLUG@"))
        .args(args)
        .output()
        .unwrap()
}

#[test]
fn info_shows_the_version() {
    let output = run(&["info"]);
    assert!(output.status.success());
    let expected = format!("@SLUG@ {}\n", core_rules::version());
    assert_eq!(String::from_utf8(output.stdout).unwrap(), expected);
}

#[test]
fn wrong_arguments_show_the_usage_and_exit_with_2() {
    for args in [&[][..], &["nonsense"], &["info", "more"]] {
        let output = run(args);
        assert_eq!(output.status.code(), Some(2));
        assert!(output.stdout.is_empty());
        assert!(output.stderr.starts_with(b"usage: "));
    }
}
