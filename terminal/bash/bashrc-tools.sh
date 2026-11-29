# >>> my-arch-setup >>>
# Interactive shell enhancements (zoxide, eza, fzf, starship)

# Zoxide (replaces cd with smart frecency jumping)
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init --cmd cd bash)"
fi

# Eza (modern ls with Nerd Font icons)
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons=always'
    alias ll='eza --icons=always -l'
    alias la='eza --icons=always -a'
    alias lla='eza --icons=always -la'
fi

# FZF (Ctrl+R fuzzy history & Tab fuzzy completion)
if [ -f /usr/share/fzf/key-bindings.bash ]; then
    source /usr/share/fzf/key-bindings.bash
fi
if [ -f /usr/share/fzf/completion.bash ]; then
    source /usr/share/fzf/completion.bash
fi

# Colorized grep, full scrollback clear & default editor
alias grep='grep --color=auto'
alias clear="clear && printf '\e[3J'"
if command -v bat >/dev/null 2>&1; then
    alias cat='bat'
fi
if command -v micro >/dev/null 2>&1; then
    export EDITOR=micro
fi

# Persistent, deduplicated Bash history
export HISTSIZE=100000
export HISTFILESIZE=100000
shopt -s histappend
export HISTCONTROL=ignoreboth:erasedups
if [[ "${PROMPT_COMMAND:-}" != *"history -a"* ]]; then
    export PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi

# Starship prompt (must be initialized near the end of ~/.bashrc)
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi
# <<< my-arch-setup <<<
