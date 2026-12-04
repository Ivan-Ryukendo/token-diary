use clap::{Parser, Subcommand};

#[derive(Parser)]
#[command(version, about)]
struct Cli {
    #[command(subcommand)]
    command: Command,
}

#[derive(Subcommand)]
enum Command {
    /// Show pairing and sync status
    Status,
}

fn main() {
    match Cli::parse().command {
        Command::Status => println!("token-diary {}: not paired", env!("CARGO_PKG_VERSION")),
    }
}
