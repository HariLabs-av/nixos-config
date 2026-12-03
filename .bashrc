# ~/.bashrc — restrained line-art prompt for openSUSE / Bash

# Load the system-wide Bash configuration first.
if [[ -r /etc/bashrc ]]; then
    . /etc/bashrc
fi

# Keep non-interactive shells quiet and fast.
[[ $- == *i* ]] || return

# Add personal executable directories without duplicating PATH entries.
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH" ;;
esac
case ":$PATH:" in
    *":$HOME/bin:"*) ;;
    *) PATH="$HOME/bin:$PATH" ;;
esac
export PATH

# ---------------------------------------------------------------------------
# Startup
# ---------------------------------------------------------------------------

# Run the greeting only in a real terminal. No forced clear-screen.
if [[ -t 1 ]]; then
    if command -v fastfetch >/dev/null 2>&1; then
        fastfetch
    fi
    printf '\n'
fi

# ---------------------------------------------------------------------------
# Prompt palette — graphite, muted teal, soft ivory, restrained amber
# ---------------------------------------------------------------------------

# These are prompt-safe ANSI sequences. The \[ and \] markers tell Bash
# that the enclosed escape sequences do not occupy terminal columns.
_C_RESET='\[\e[0m\]'
_C_DIM='\[\e[38;5;244m\]'
_C_TEXT='\[\e[38;5;252m\]'
_C_TEAL='\[\e[38;5;109m\]'
_C_GREEN='\[\e[38;5;114m\]'
_C_AMBER='\[\e[38;5;179m\]'
_C_RED='\[\e[38;5;167m\]'
_C_PURPLE='\[\e[38;5;146m\]'

# Choose a subtle identity accent for root and containers.
_prompt_identity_color() {
    if (( EUID == 0 )); then
        printf '%s' "$_C_RED"
    elif [[ -f /run/.containerenv || -f /.dockerenv ]]; then
        printf '%s' "$_C_PURPLE"
    else
        printf '%s' "$_C_TEAL"
    fi
}

# ---------------------------------------------------------------------------
# Two-line prompt
# ---------------------------------------------------------------------------

__refined_prompt() {
    local last_status=$?
    local identity_color status_color location host_label context_label

    identity_color="$(_prompt_identity_color)"
    status_color="$_C_GREEN"
    (( last_status == 0 )) || status_color="$_C_RED"

    # Keep the context explicit without emoji or decorative pictograms.
    if (( EUID == 0 )); then
        context_label='root'
    elif [[ -f /run/.containerenv || -f /.dockerenv ]]; then
        context_label='container'
    else
        context_label=''
    fi

    host_label='\u@\h'
    location='\w'

    # First line: identity and local time.
    # Second line: current directory and a status-coloured prompt marker.
    PS1="${_C_DIM}╭─${_C_RESET} ${identity_color}${host_label}${_C_RESET}"
    if [[ -n $context_label ]]; then
        PS1+=" ${_C_DIM}·${_C_RESET} ${identity_color}${context_label}${_C_RESET}"
    fi
    PS1+=" ${_C_DIM}│${_C_RESET} ${_C_AMBER}◷ \A${_C_RESET}\n"
    PS1+="${_C_DIM}╰─${_C_RESET} ${_C_TEXT}${location}${_C_RESET} ${status_color}❯${_C_RESET} "

    # A failed previous command is visible without adding noise to every prompt.
    if (( last_status != 0 )); then
        PS1="${_C_DIM}╭─${_C_RESET} ${identity_color}${host_label}${_C_RESET}"
        if [[ -n $context_label ]]; then
            PS1+=" ${_C_DIM}·${_C_RESET} ${identity_color}${context_label}${_C_RESET}"
        fi
        PS1+=" ${_C_DIM}│${_C_RESET} ${_C_AMBER}◷ \A${_C_RESET} ${_C_RED}! ${last_status}${_C_RESET}\n"
        PS1+="${_C_DIM}╰─${_C_RESET} ${_C_TEXT}${location}${_C_RESET} ${_C_RED}❯${_C_RESET} "
    fi
}

# Preserve any PROMPT_COMMAND configured by the system, then draw our prompt.
# The system-wide configuration is normally empty, but this avoids clobbering it.
if [[ -n ${PROMPT_COMMAND-} ]]; then
    PROMPT_COMMAND="${PROMPT_COMMAND}; __refined_prompt"
else
    PROMPT_COMMAND='__refined_prompt'
fi

# ---------------------------------------------------------------------------
# Personal shortcuts
# ---------------------------------------------------------------------------

alias aur-apps='distrobox enter aur-apps'
export ANI_CLI_SKIP_INTRO=1
# NixOS configuration Git shortcut
nixgit() {
    sudo --preserve-env=SSH_AUTH_SOCK git -C /etc/nixos "$@"
}
