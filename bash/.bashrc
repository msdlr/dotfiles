# Source default conf
[ -f /etc/skel/.bashrc ] && . /etc/skel/.bashrc
# Source bash_completion
[ -f /etc/bash_completion ] && . /etc/bash_completion

function git_branch() {
    # Current branch
    GIT_BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" || return

    if [ -n "$GIT_BRANCH" ]; then
        # Ahead/behind counts
        ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null)
        behind=$(git rev-list --count HEAD..@{u} 2>/dev/null)

        local gst=""

        [ -n "$ahead" ]  && [ "$ahead" -gt 0 ]  && gst="${gst}▲${ahead} "
        [ -n "$behind" ] && [ "$behind" -gt 0 ] && gst="${gst}▼${behind}"

        # Trim trailing space
        gst="${gst%" "}"

        # Wrap in brackets only if non-empty
        if [ -n "$gst" ]; then
            echo "(${GIT_BRANCH} ${gst}) "
        else
            echo "(${GIT_BRANCH}) "
        fi
    fi
}

function cur_short_path() {
	[ "${PWD}" = "${HOME}" ] && echo "~" && return
	pwd | sed "s|^${HOME}|~|g; s|^/home/|~|; s|^/Users/|~|"
}

# Setup $PATH, other envvars, aliases, etc
for cfg in $(ls ${HOME}/.config/shell/*[\.sh,\.bash] 2>/dev/null)
do
    #echo "loaded ${cfg}"
    source ${cfg}
done
for cfg in $(ls ${HOME}/.config/shell/*[\.sh,\.bash] 2>/dev/null)
do
    #echo "loaded ${cfg}"
    source ${cfg}
done

if [[ -n $SSH_CLIENT ]]
then
	# SSH shell
	PS1='\[\e[0;31m\]\u\[\e[0;31m\]@\[\e[0;31m\]\h \[\e[0;32m\]$(cur_short_path) \[\e[0;1;35m\]$(git_branch)\[\e[0;93m\]\$ \[\e[0m\]'
else
	# Local shell
	PS1='\[\e[0;34m\]$(cur_short_path) \[\e[0;1;35m\]$(git_branch)\[\e[0;93m\]\$ \[\e[0m\]'
fi


if command -v fzf &> /dev/null; then
    eval "$(fzf --bash 2>/dev/null)" || source /usr/share/doc/fzf/examples/key-bindings.bash
fi

if command -v atuin &> /dev/null; then
    eval "$(atuin init bash)"
fi

if command -v docker &> /dev/null; then
    eval "$(docker completion bash)"
fi

if command -v appman &> /dev/null; then
    source "$XDG_DATA_HOME/bash-completion/completions/appman"
fi

alias reload="source $HOME/.bashrc"

bind 'set show-all-if-ambiguous on' 2>/dev/null
bind 'TAB:menu-complete' 2>/dev/null

# Remove whole words with CTRL
bind '"\C-h":backward-kill-word'
bind '"\C-f":kill-word'

# Auto execute on cd
cd () {
    builtin cd "$@"
    OLDPS1=$PS1
    [ -f "${XDG_CONFIG_HOME}/shell/python-venv.sh" ] && source "${XDG_CONFIG_HOME}/shell/python-venv.sh"
    PS1=$OLDPS1
    unset OLDPS1
}