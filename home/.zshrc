# History
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE SHARE_HISTORY

# Completion: menu, case-insensitive
FPATH="$HOMEBREW_PREFIX/share/zsh/site-functions:$FPATH"
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Up and down search history by what is already typed
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search

export EDITOR='code --wait'
export VISUAL="$EDITOR"

alias brewup='brew update && brew upgrade && brew cleanup'
alias zshconfig='code ~/.zshrc'
alias reload='exec zsh'
alias drift='~/.home/scripts/drift.sh' # what is not on GitHub yet
alias ..='cd ..'
alias ...='cd ../..'

# Load ./.env into the current shell
dotenv() {
  [[ -f .env ]] || return 0
  set -a
  source .env
  set +a
}

# Android builds (Brewfile.android)
if [[ -d "$HOME/Library/Android/sdk" ]]; then
  export JAVA_HOME="$HOMEBREW_PREFIX/opt/openjdk@17"
  export ANDROID_HOME="$HOME/Library/Android/sdk"
  export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
fi

# A missing tool must not break the shell
has() { command -v "$1" >/dev/null }
has fnm && eval "$(fnm env --use-on-cd --version-file-strategy=recursive)"
has fzf && [[ -t 0 ]] && source <(fzf --zsh)
has zoxide && eval "$(zoxide init zsh)"
has starship && eval "$(starship init zsh)"

# Machine-local and work settings. Lives in private/.zshrc.local.
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Highlighting must be loaded last
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  plugin="$HOMEBREW_PREFIX/share/$plugin/$plugin.zsh"
  [[ -f $plugin ]] && source $plugin
done
unset plugin
