# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH
if [ -z "$TMUX" ]; then
  # get the number of sessions
  num_sessions=$(tmux list-sessions | wc -l | tr -d ' ')

  # find the first unattached session and attach to it
  unattached_session=$(tmux list-sessions -F "#{session_name} #{session_attached}" | awk '$2=="0" {print $1; exit}')
  if [ -n "$unattached_session" ]; then
    tmux attach-session -t "$unattached_session"
    exit
  fi

  # if all sessions are attached, create a new session with the next integer
  session_name=$((num_sessions))
  tmux new-session -A -s "$session_name"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# .oh-my-zsh/themes/joytide.zsh-theme
export VIRTUAL_ENV_DISABLE_PROMPT=1
ZSH_THEME="joytide"

zstyle ':omz:update' mode reminder  # just remind me to update when it's time

plugins=(git tmux autojump zsh-autosuggestions zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

# User configuration

if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls -A --color=auto'
    alias dir='dir --color=auto'
    alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
    alias school='cd ~/Documents/ESILV/A5'
    alias diff='diff --color=auto'
    alias ip='ip -c'
fi

git() {
    if [[ $@ == "poule" ]]; then
        command git pull
    else
        command git "$@"
    fi
}


# colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias ls='ls -A --color=auto'
alias l='ls -CF'
alias cryptohack="docker run -p 127.0.0.1:8888:8888 -it hyperreality/cryptohack"
alias x='xdg-open'
alias clipboard='xclip -selection clipboard'
alias lock="~/.config/i3/blur"
alias wpscan="docker run -it --rm wpscanteam/wpscan"
alias testssl='docker run --rm -ti  drwetter/testssl.sh'
alias joomscan='perl /home/clovis/opt/joomscan/joomscan.pl'
alias venvs="ls -alh ~/venvs"
alias newlinetocomma="sed ':a;N;\$!ba;s/\n/, /g'"
alias removelastchar="sed 's/.$//'"
alias code="codium"
alias typora="firejail --no3d --nosound --nodbus --seccomp --net=none --whitelist=/home/clovis/recon_pentest_cheatsheets --whitelist=/home/clovis/.config/Typora '/usr/bin/typora-unjailed' --no-sandbox /home/clovis/"
alias random="head -c 16 /dev/urandom | od -An -tx1 | tr -d ' '"
alias categorize-rustscan='~/.local/bin/categorize-rustscan.sh'
alias categorize-nmap='~/.local/bin/categorize-nmap.sh'

function volatility() {
  docker run -it --rm -v $(pwd):/data:ro -v $(pwd)/profiles:/plugins blacktop/volatility --plugins=/plugins $@
}

function rsactftool() {
  docker run -it --rm -v $(pwd):/data razaborg/rsactftool $@
}

function activate() {
  source $HOME/venvs/$1/bin/activate
}

# Rust
if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi
# Ruby
if [ -d "$HOME/.rbenv" ]; then
  export PATH="$HOME/.rbenv/bin:$PATH"
  eval "$(rbenv init -)"
  export PATH="$HOME/.rbenv/plugins/ruby-build/bin:$PATH"
  export RUBY_CONFIGURE_OPTS="--with-openssl-dir=/opt/openssl-1.1.1o/"
fi

# Go
if [ -d "$HOME/go" ]; then
  export PATH="$HOME/go/bin:$PATH"
fi

# More paths
export PATH="$HOME/.local/bin:$PATH"
export PATH="$PATH:/usr/sbin"

#setopt noincappendhistory
#setopt nosharehistory

# Node
if [ -d "$HOME/.nvm" ]; then
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
fi

eval "$(zoxide init zsh --cmd cd)"

HISTSIZE=1000000
SAVEHIST=1000000
HISTFILE=~/.zsh_history
AWS_PAGER=""