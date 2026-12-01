# Joytide Fish configuration. Place this file at ~/.config/fish/config.fish.

function __joytide_tmux --description 'Attach to a detached tmux session or create a numbered Fish session'
    set -l detached_sessions (command tmux list-sessions -f '#{==:#{session_attached},0}' -F '#{session_id}' 2>/dev/null)
    if set -q detached_sessions[1]
        command tmux attach-session -t "$detached_sessions[1]"
        return
    end

    set -l sessions (command tmux list-sessions -F '#{session_name}' 2>/dev/null)
    set -l name (count $sessions)
    while contains -- "$name" $sessions
        set name (math "$name + 1")
    end

    set -lx SHELL (status fish-path)
    command tmux new-session -d -s "$name" "$SHELL" -l
    and command tmux set-option -t "=$name" default-shell "$SHELL"
    and command tmux attach-session -t "=$name"
end

function activate --description 'Activate a Python virtual environment from ~/venvs'
    if test (count $argv) -ne 1
        printf 'Usage: activate NAME\n' >&2
        return 2
    end

    set -l script "$HOME/venvs/$argv[1]/bin/activate.fish"
    if not test -r "$script"
        printf 'Fish activation script not found: %s\n' "$script" >&2
        return 1
    end
    source "$script"
end

function fish_prompt --description 'Joytide two-line prompt'
    if not set -q __joytide_prompt_user
        set -g __joytide_prompt_user (id -un)
        set -g __joytide_prompt_host (hostname)
        set -g __joytide_prompt_user_color green
        if test (id -u) -eq 0
            set -g __joytide_prompt_user_color red
        end
    end

    set -l host_color green
    if test -n "$SSH_CLIENT$SSH2_CLIENT$SSH_CONNECTION"
        set host_color red
    end
    set -l reset "$(set_color normal)"
    printf '╭─%s%s%s@%s%s%s %s%s%s ' "$(set_color $__joytide_prompt_user_color)" \
        "$__joytide_prompt_user" "$(set_color cyan)" \
        "$(set_color $host_color)" "$__joytide_prompt_host" $reset \
        "$(set_color --bold blue)" "$(prompt_pwd --dir-length 0)" $reset

    set -l ref (command git symbolic-ref --quiet --short HEAD 2>/dev/null)
    if test $status -eq 1
        # A detached HEAD is displayed as its exact tag or short commit ID.
        set ref (command git describe --tags --exact-match HEAD 2>/dev/null)
        or set ref (command git rev-parse --short HEAD 2>/dev/null)
    end
    if set -q ref[1]
        printf '%s‹%s› %s' "$(set_color yellow)" "$ref" $reset
    end

    if test -n "$PROXYCHAINS_CONF_FILE"
        printf '%s[proxychains]%s' "$(set_color --bold yellow)" $reset
    end
    if test -n "$VIRTUAL_ENV"
        printf '%s~%s~%s' "$(set_color --bold magenta)" "$(path basename -- "$VIRTUAL_ENV")" $reset
    end
    if test -x "$HOME/.rvm/bin/rvm-prompt"
        set -l ruby ("$HOME/.rvm/bin/rvm-prompt" i v g 2>/dev/null)
        if set -q ruby[1]
            printf '%s‹%s›%s' "$(set_color red)" "$ruby" $reset
        end
    end

    printf '\n╰─'
    if test "$__joytide_prompt_user_color" = red
        set_color red
    end
    printf '➤ %s ' $reset
end

function fish_right_prompt --description 'Show the last nonzero exit status'
    set -l last_status $status
    if test $last_status -ne 0
        printf '%s%d ↵%s' "$(set_color red)" $last_status "$(set_color normal)"
    end
end

function git --wraps git --description 'Git with the poule shortcut'
    if test (count $argv) -eq 1; and test "$argv[1]" = poule
        command git pull
    else
        command git $argv
    end
end

function newlinetocomma --description 'Join input lines with a comma and space'
    command sed ':a;N;$!ba;s/\n/, /g' $argv
end

# Keep PATH changes local to the current shell and its children.
fish_add_path --path "$HOME/.local/bin" "$HOME/go/bin" "$HOME/.rbenv/plugins/ruby-build/bin" "$HOME/.rbenv/bin" "$HOME/.cargo/bin"
fish_add_path --path --append /usr/sbin

set -gx AWS_PAGER ""
set -gx VIRTUAL_ENV_DISABLE_PROMPT 1
set -gx GCC_COLORS 'error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

if not status is-interactive
    return
end

if command -q dircolors
    set -l args
    if test -r "$HOME/.dircolors"
        set args "$HOME/.dircolors"
    end
    set -l assignment (command dircolors -b $args 2>/dev/null)
    set -l colors (string match --regex "^LS_COLORS='(.*)';\$" -- $assignment)
    if set -q colors[2]
        set -gx LS_COLORS "$colors[2]"
    end
end

alias ls 'ls -A --color=auto'
alias ll 'ls -alF'
alias l 'ls -CF'
alias dir 'dir --color=auto'
alias vdir 'vdir --color=auto'
alias grep 'grep --color=auto'
alias fgrep 'fgrep --color=auto'
alias egrep 'egrep --color=auto'
alias diff 'diff --color=auto'
alias ip 'ip -c'
alias school 'cd ~/Documents/ESILV/A5'
alias x xdg-open
alias clipboard 'xclip -selection clipboard'
alias lock '~/.config/i3/blur'
alias code codium
alias venvs 'ls -alh ~/venvs'
alias removelastchar "sed 's/.\$//'"
alias categorize-nmap '~/.local/bin/categorize-nmap.sh'
alias categorize-rustscan '~/.local/bin/categorize-rustscan.sh'
alias joomscan 'perl ~/opt/joomscan/joomscan.pl'
alias typora 'firejail --no3d --nosound --nodbus --seccomp --net=none --whitelist="$HOME/recon_pentest_cheatsheets" --whitelist="$HOME/.config/Typora" /usr/bin/typora-unjailed --no-sandbox "$HOME/"'

alias cryptohack 'docker run -p 127.0.0.1:8888:8888 -it hyperreality/cryptohack'
alias wpscan 'docker run -it --rm wpscanteam/wpscan'
alias testssl 'docker run --rm -ti drwetter/testssl.sh'
alias volatility 'docker run -it --rm -v "$PWD:/data:ro" -v "$PWD/profiles:/plugins" blacktop/volatility --plugins=/plugins'
alias rsactftool 'docker run -it --rm -v "$PWD:/data" razaborg/rsactftool'

abbr --add random "head -c 16 /dev/urandom | od -An -tx1 | tr -d ' '"
abbr --add g git
abbr --add ga git add
abbr --add gb git branch
abbr --add gc git commit --verbose
abbr --add gco git checkout
abbr --add gd git diff
abbr --add gl git pull
abbr --add gp git push
abbr --add gst git status
abbr --add gsw git switch

if command -q rbenv
    command rbenv init - --no-rehash fish | source
    set -gx RUBY_CONFIGURE_OPTS '--with-openssl-dir=/opt/openssl-1.1.1o/'
end

if command -q zoxide
    command zoxide init fish --cmd cd | source
else if command -q autojump; and test -r /usr/share/autojump/autojump.fish
    source /usr/share/autojump/autojump.fish
end

# Set JOYTIDE_TMUX_AUTOSTART=0 before launching Fish to skip auto-attach.
if test -z "$TMUX"; and test "$JOYTIDE_TMUX_AUTOSTART" != 0; and isatty stdin; and isatty stdout; and command -q tmux
    __joytide_tmux
end