# Environment for each zsh shell, also scripts and agent commands. ~/.zshenv links to this file.

# Path
typeset -U path PATH manpath MANPATH

# XDG folders
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"

# Editor
export EDITOR="nvim"
export VISUAL="nvim"

# Locale
# macOS has en_US.UTF-8. A Linux computer can have only C.UTF-8. A locale that is not installed
# makes each program print "Cannot set LC_CTYPE to default locale".
if [[ "$OSTYPE" == darwin* ]] || locale -a 2>/dev/null | grep -qix 'en_US\.utf-\{0,1\}8'; then
    export LANG="en_US.UTF-8"
else
    export LANG="C.UTF-8"
fi

# Cache for slow setup commands
# "zdot_init_cache NAME KEY CMD..." saves the output of CMD, then sets REPLY to the path of the file.
# The caller sources REPLY at the top level, because "typeset" in a function makes a local variable.
# A new KEY, such as a new binary path after an upgrade, runs CMD again.
# After a change to how a file makes its cache, delete ~/.cache/zsh/init. The next shell makes it again.
zdot_init_cache() {
    REPLY="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init/$1.zsh"
    local key="# $2" first=""
    [ -f "$REPLY" ] && read -r first <"$REPLY"
    [ "$first" = "$key" ] && return 0
    command mkdir -p "${REPLY:h}"
    if { print -r -- "$key" && "${@:3}"; } >|"$REPLY.$$" 2>/dev/null; then
        command mv -f "$REPLY.$$" "$REPLY"
    else
        command rm -f "$REPLY.$$"
        return 1
    fi
}

# Local overrides
# This file is first, because it sets zdot_company for the secrets below.
if [ -f "$HOME/.zshenv.local" ]; then
    . "$HOME/.zshenv.local"
fi

# Secrets
# They are outside the repo, so git cannot commit them.
# Put tokens in the Keychain with secret-set, not in these files. See config/zsh/modules/aliases.zsh.
zdot_config_dir="${${(%):-%x}:A:h}"
zdot_secrets_dir="$XDG_CONFIG_HOME/zsh/private"
if [ -f "$zdot_secrets_dir/secrets.zsh" ]; then
    . "$zdot_secrets_dir/secrets.zsh"
fi

# Company
# If zdot_company is set, load its secrets and its exports. Their values win over the values above.
# zdot_company_dir tells .zshrc where to find the company aliases.
# The name must start with a letter or a digit, so that it cannot be a path such as "..".
unset zdot_company_dir
case "${zdot_company:-}" in
    "" | [!A-Za-z0-9]* | *[!A-Za-z0-9._-]*) ;;
    *)
        # install-agents.sh reads it to warn when the agent rules use a different company.
        export zdot_company
        if [ -f "$zdot_secrets_dir/$zdot_company.secrets.zsh" ]; then
            . "$zdot_secrets_dir/$zdot_company.secrets.zsh"
        fi
        if [ -d "$zdot_config_dir/companies/$zdot_company" ]; then
            zdot_company_dir="$zdot_config_dir/companies/$zdot_company"
            if [ -f "$zdot_company_dir/env.zsh" ]; then
                . "$zdot_company_dir/env.zsh"
            fi
        fi
        ;;
esac
unset zdot_config_dir zdot_secrets_dir
