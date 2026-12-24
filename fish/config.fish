# Disable the default greeting
set -g fish_greeting

# PATH (prepends and deduplicates)
fish_add_path /opt/homebrew/bin /opt/homebrew/sbin ~/.local/bin

# Environment variables
set -gx EDITOR nvim
set -gx VISUAL nvim

# Abbreviations (expand on Space/Enter)
abbr -a ll 'ls -la'
abbr -a g 'git'

abbr -a vim "nvim"

# Homebrew OpenSSH ssh-agent with a fixed socket (avoids spawning duplicates)
set -gx SSH_AUTH_SOCK "$HOME/.ssh/homebrew-agent.sock"
if not test -S $SSH_AUTH_SOCK
    /opt/homebrew/bin/ssh-agent -a $SSH_AUTH_SOCK >/dev/null
end

# Disable default welcome message
set -g fish_greeting

# --- Fzf
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git -d 3'
if type -q fzf
    fzf --fish | source
end

# --- Programming Languages & Toolchains
set -gx GOPATH "$HOME/go"

# Prepend high-priority paths (deduplicates automatically)
fish_add_path \
    "$HOME/.local/bin" \
    "$HOME/.cabal/bin" \
    "$HOME/.ghcup/bin" \
    "$HOME/.jabba/jdk/zulu@1.17.0-13/Contents/Home/bin" \
    "/opt/homebrew/opt/rustup/bin" \
    "$HOME/Downloads/zig-0.17.1/zls"

# Append lower-priority paths (matching PATH=$PATH:... in your .zshrc)
fish_add_path --append \
    "$GOPATH/bin" \
    "$HOME/Downloads/zig-0.17.1"

# Kubectl Krew
if set -q KREW_ROOT
    fish_add_path -g "$KREW_ROOT/bin"
else
    fish_add_path -g "$HOME/.krew/bin"
end

# ## Postgres CLIs
# fish_add_path "/opt/homebrew/opt/libpq/bin"

# ## NodeJS/pnpm
# set -gx PNPM_HOME "$HOME/Library/pnpm"
# fish_add_path "$PNPM_HOME"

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

# --- Aliases & Abbreviations
# Abbreviations expand inline on Space/Enter so history and completions stay clean
abbr -a :q exit
abbr -a claer clear
# abbr -a ls lsr

# Aliases (wrap commands transparently so completions and flags pass through)
alias docker="podman"
alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
alias npx="npx --no"
alias mc="mc --nosubshell"
alias nu="/opt/homebrew/bin/nu --config-home ~/.config/nushell"

if test -d /Applications/Ghostty.app/Contents/Resources/terminfo
    set -gx TERMINFO /Applications/Ghostty.app/Contents/Resources/terminfo
end


zoxide init fish | source
