# Setup for each interactive zsh shell. ~/.zshrc links to this file.

# SSH
# An SSH login attaches to the tmux session "main". The programs in it continue after the connection stops.
# Detach, and the login closes. Set zdot_ssh_tmux=0 in ~/.zshenv.local to stop this.
# A "cmux ssh" shell does not attach. cmux keeps it after a disconnect, and each split needs its own shell.
# cmux sets CMUX_TUI_TERMINAL_ID in these shells. Older versions of cmux set CMUX_REAL_ZDOTDIR.
# A Cursor, VS Code, or North Code terminal does not attach. Their servers start over SSH, so their terminals
# also have SSH_CONNECTION. If they attach, each terminal tab shows the same tmux session.
if [ -n "${SSH_CONNECTION:-}" ] && [ -z "${TMUX:-}" ] &&
    [ -z "${CMUX_TUI_TERMINAL_ID:-}${CMUX_REAL_ZDOTDIR:-}" ] &&
    [ -z "${VSCODE_IPC_HOOK_CLI:-}${OPENCODE:-}" ] && [ "${TERM_PROGRAM:-}" != vscode ] &&
    [ "${zdot_ssh_tmux:-1}" != 0 ] &&
    [ -t 0 ] && [ -t 1 ] && command -v tmux >/dev/null 2>&1; then
    tmux new-session -A -s main && exit
fi

# Options
setopt AUTO_CD GLOB_DOTS EXTENDED_GLOB CORRECT INTERACTIVE_COMMENTS

# Modules
zdot_config_dir="${${(%):-%x}:A:h}"
if [ -z "${zdot_zsh_modules+set}" ]; then
    zdot_zsh_modules=(history keybinds completions aliases fzf termbg)
    # termbg changes the Ghostty background. Ghostty runs on the Mac, so Linux does not load it.
    if [[ "$OSTYPE" != darwin* ]]; then
        zdot_zsh_modules=(${zdot_zsh_modules:#termbg})
    fi
fi
for zdot_module in $zdot_zsh_modules; do
    . "$zdot_config_dir/modules/$zdot_module.zsh"
done
unset zdot_module zdot_config_dir

# Company
# .zshenv sets zdot_company_dir when zdot_company names a company folder.
if [ -n "${zdot_company_dir:-}" ] && [ -f "$zdot_company_dir/aliases.zsh" ]; then
    . "$zdot_company_dir/aliases.zsh"
fi

# Prompt
# Use the cache for "starship init zsh". A new binary or a changed config runs it again.
# The cache keeps the value of PROMPT2, so a new shell does not run starship for it.
# Without right_format in the config, RPROMPT is always empty. The cache drops it.
# Thus, each prompt runs starship one time, not two times.
_zdot_starship_init() {
    local config="$1" init line right=""
    [ -r "$config" ] && [[ "$(<"$config")" == (|*$'\n')right_format* ]] && right=1
    init="$(starship init zsh)" || return
    for line in "${(@f)init}"; do
        case "$line" in
            # STARSHIP_SHELL=zsh adds the %{ %} marks, so zsh measures the width of the prompt correctly.
            PROMPT2=*) print -r -- "PROMPT2=${(q)$(STARSHIP_SHELL=zsh starship prompt --continuation)}" ;;
            RPROMPT=*) if [ -n "$right" ]; then print -r -- "$line"; fi ;;
            *) print -r -- "$line" ;;
        esac
    done
}
if (( $+commands[starship] )); then
    zdot_starship_config="${STARSHIP_CONFIG:-$XDG_CONFIG_HOME/starship.toml}"
    zdot_starship_key=()
    zmodload -F zsh/stat b:zstat
    zstat -A zdot_starship_key +mtime "$zdot_starship_config" 2>/dev/null
    zdot_starship_key="${commands[starship]:A} $zdot_starship_key"
    if zdot_init_cache starship "$zdot_starship_key" _zdot_starship_init "$zdot_starship_config"; then
        . "$REPLY"
    fi
    unset zdot_starship_config zdot_starship_key
fi
unfunction _zdot_starship_init

# zoxide
if (( $+commands[zoxide] )) && zdot_init_cache zoxide "${commands[zoxide]:A}" zoxide init zsh; then
    . "$REPLY"
fi

# Local overrides
if [ -f "$HOME/.zshrc.local" ]; then
    . "$HOME/.zshrc.local"
fi
