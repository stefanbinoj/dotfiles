export PATH="$HOME/.local/bin:$PATH"

DISABLE_UNTRACKED_FILES_DIRTY="true"
HIST_STAMPS="dd/mm/yyyy"
KEYTIMEOUT=1
export EDITOR="nvim"
export VISUAL="nvim"

# zinit (mkdir -p "$HOME/.local/share/zinit" && git clone --branch main https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git")
source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"

zinit light zsh-users/zsh-autosuggestions
zinit light romkatv/zsh-defer
zsh-defer bindkey '^ ' autosuggest-accept

zinit wait lucid for \
    zsh-users/zsh-syntax-highlighting

zinit snippet OMZL::async_prompt.zsh
zinit snippet OMZL::git.zsh
setopt PROMPT_SUBST
zinit snippet OMZT::robbyrussell.zsh-theme

# tab completion
autoload -Uz compinit
compinit -C

# edit command in nvim
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# mise
eval "$(mise activate zsh)"

# zoxide
eval "$(zoxide init zsh)"

# autin
. "$HOME/.atuin/bin/env"
eval "$(atuin init zsh --disable-up-arrow)"

# Auto-activate Python virtual environments
chpwd() {
  if [[ -d .venv ]]; then
    source .venv/bin/activate
  fi
}

# orbstack
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# Aliases
alias zed="open -a /Applications/Zed.app -n"
alias vi=nvim
alias lg=lazygit
alias ld=lazydocker
alias cat=bat

# tmx .
tmx() {
  if (( $# == 0 )); then
    "$HOME/.local/bin/tmux-sessionizer"
  else
    TMUX_SESSION_NAME="${1:A}" "$HOME/.local/bin/tmux-sessionizer" "${1:A}"
  fi
}

# Added by Antigravity CLI installer
export PATH="/Users/stefanbinoj/.local/bin:$PATH"
