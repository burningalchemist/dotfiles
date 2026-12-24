# Only load in interactive shells
status is-interactive; or exit

# --- Branching & Checkout ---
abbr -a gb  git branch
abbr -a gco git checkout
abbr -a gsw git switch

abbr -a kubectx "kubectl ctx"
abbr -a kubens "kubectl ns"
abbr -a pip "pip3"
abbr -a vim "nvim"
abbr -a k "kubectl"
abbr -a watch 'watch '
abbr -a imgcat "viu"
abbr -a vimdiff "nvim -d"

abbr -a cfg 'cd ~/.config'
abbr -a cpwd 'pwd|pbcopy'
abbr -a note 'nvim ~/Notes/'
abbr -a vp 'pbpaste | nvim'
abbr -a vt 'nvim +terminal'
abbr -a vdro 'nvim -d -R'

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

