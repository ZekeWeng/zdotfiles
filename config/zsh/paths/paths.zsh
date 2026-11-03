# Paths for the shell.

# Functions
# Each function adds the folder in $1 to PATH, if the folder exists. .zshenv runs typeset -U, so PATH has no duplicates.
zdot_path_prepend() {
    if [ -d "$1" ]; then
        path=("$1" $path)
    fi
}

zdot_path_append() {
    if [ -d "$1" ]; then
        path+=("$1")
    fi
}

# Homebrew
# "brew shellenv" takes about 15 ms, so use the cache. A brew update changes shellenv.sh, which runs it again.
for zdot_brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [ -x "$zdot_brew" ] || continue
    zdot_brew_key=()
    zmodload -F zsh/stat b:zstat
    zstat -A zdot_brew_key +mtime "${zdot_brew:A:h:h}/Library/Homebrew/cmd/shellenv.sh" 2>/dev/null
    if zdot_init_cache brew "${zdot_brew:A} $zdot_brew_key" "$zdot_brew" shellenv zsh; then
        . "$REPLY"
    fi
    break
done
unset zdot_brew zdot_brew_key

# Local bin
zdot_path_prepend "$HOME/.local/bin"

# Go
if command -v go >/dev/null 2>&1; then
    export GOPATH="${GOPATH:-$HOME/go}"
    zdot_path_prepend "$GOPATH/bin"
fi

# Rust
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# Python
for zdot_python_bin in "$HOME"/Library/Python/3.*/bin(N); do
    zdot_path_prepend "$zdot_python_bin"
done
unset zdot_python_bin

# Homebrew keg-only formulas
if [ -z "${zdot_brew_kegs+set}" ]; then
    zdot_brew_kegs=(node@22 postgresql@15 rustup)
fi
for zdot_keg in $zdot_brew_kegs; do
    zdot_path_prepend "${HOMEBREW_PREFIX:-}/opt/$zdot_keg/bin"
done
unset zdot_keg
