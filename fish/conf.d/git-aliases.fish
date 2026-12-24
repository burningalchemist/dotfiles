# Only load in interactive shells
status is-interactive; or exit

# --- Branching & Checkout ---
abbr -a gb  git branch
abbr -a gco git checkout
abbr -a gsw git switch
abbr -a gst git status

# --- Staging & Commits ---
abbr -a ga  git add
abbr -a gaa git add --all
abbr -a gc  git commit -v
abbr -a gca git commit -v --amend

# --- Inspecting History ---
abbr -a gs  git status -s
abbr -a gl  git pull
abbr -a gd  git diff

# --- Git Log ---
abbr -a glg 'git log --stat'
abbr -a glgp 'git log --stat --patch'
abbr -a glo 'git log --oneline --decorate'
abbr -a glol "git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset'"
abbr -a glols "git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --stat"
abbr -a glog 'git log --oneline --decorate --graph'
abbr -a gloga 'git log --oneline --decorate --graph --all'

# --- Pushing & Pulling ---
abbr -a ggpush 'git push origin (git rev-parse --abbrev-ref HEAD)'
abbr -a ggpull 'git pull origin (git rev-parse --abbrev-ref HEAD)'
