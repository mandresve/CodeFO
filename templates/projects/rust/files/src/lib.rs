//! The rules and the data. Nothing here prints or reads arguments: that is `main.rs`.

/// The version in `Cargo.toml`.
pub fn version() -> &'static str {
    env!("CARGO_PKG_VERSION")
}
