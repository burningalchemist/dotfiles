# Disable the default greeting
set -g fish_greeting
# Use the default colors for errors
set -g fish_color_error normal

# Environment variables
set -gx EDITOR nvim
set -gx VISUAL nvim

# PATH (prepends and deduplicates)
fish_add_path \
    "$HOME/.local/bin" \
    "/opt/homebrew/opt/rustup/bin" \
    "/opt/homebrew/bin" \
    "/opt/homebrew/sbin"

# Append lower-priority paths (matching PATH=$PATH:... in your .zshrc)
fish_add_path --append \
    "$GOPATH/bin" \
    "$HOME/Downloads/zig-0.17.1" \
    "$HOME/.ghcup/bin" \
    "$HOME/.cabal/bin" \
    "$HOME/.krew/bin" \
    "$HOME/.jabba/jdk/zulu@1.17.0-13/Contents/Home/bin"

# Homebrew OpenSSH ssh-agent with a fixed socket (avoids spawning duplicates)
set -gx SSH_AUTH_SOCK "$HOME/.ssh/homebrew-agent.sock"
if not test -S $SSH_AUTH_SOCK
    /opt/homebrew/bin/ssh-agent -a $SSH_AUTH_SOCK >/dev/null
end

# --- Fzf
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git -d 3'
if type -q fzf
    fzf --fish | source
end

# --- Programming Languages & Toolchains
set -gx GOPATH "$HOME/go"

# FNM (Fast Node Manager)
if type -q fnm
    fnm env --use-on-cd --shell fish | source
end

# Google Cloud SDK (Fish includes native .fish equivalents alongside .zsh.inc)
if test -f "$HOME/google-cloud-sdk/path.fish.inc"
    source "$HOME/google-cloud-sdk/path.fish.inc"
end
if test -f "$HOME/google-cloud-sdk/completion.fish.inc"
    source "$HOME/google-cloud-sdk/completion.fish.inc"
end

# Terminal info for Ghostty (fixes colors)
if test -d /Applications/Ghostty.app/Contents/Resources/terminfo
    set -gx TERMINFO /Applications/Ghostty.app/Contents/Resources/terminfo
end

zoxide init fish | source
