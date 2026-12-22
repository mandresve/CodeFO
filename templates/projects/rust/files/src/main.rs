//! The command line. A command returns the text to print, or an error for the user in one line.

use std::process::ExitCode;

const USAGE: &str = "usage: @SLUG@ info";

enum Failure {
    /// Wrong arguments: the usage, and exit code 2.
    Usage,
}

fn run(args: &[String]) -> Result<String, Failure> {
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    match args.as_slice() {
        ["info"] => Ok(format!("@SLUG@ {}", core_rules::version())),
        _ => Err(Failure::Usage),
    }
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    match run(&args) {
        Ok(text) => {
            println!("{text}");
            ExitCode::SUCCESS
        }
        Err(Failure::Usage) => {
            eprintln!("{USAGE}");
            ExitCode::from(2)
        }
    }
}
