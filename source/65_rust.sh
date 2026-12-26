
export RUSTUP_BIN="$(brew --prefix rustup)/bin"
export PATH="$RUSTUP_BIN:$(path_remove $RUSTUP_BIN)"
