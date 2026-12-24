#!/bin/sh
# Rust via rustup (~/.cargo, ~/.rustup); `rustup update` keeps it current.
# --no-modify-path: dot_bashrc and dot_bash_profile already source ~/.cargo/env.
# run_once reruns whenever this file changes, and every step is idempotent.
set -e
command -v rustup >/dev/null || [ -x "$HOME/.cargo/bin/rustup" ] ||
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
    sh -s -- -y --no-modify-path --default-toolchain stable --profile default
. "$HOME/.cargo/env"

# Editor support (nvim's rust_analyzer LSP config) and offline docs (`rustup doc`)
rustup component add rust-src rust-analyzer rust-docs

# Cargo-installed tools. rustlings runs the course; its exercises live outside
# chezmoi (`rustlings init` in ~/workspace).
command -v rustlings >/dev/null || cargo install --locked rustlings
