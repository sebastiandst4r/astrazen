# /etc/bash.bashrc
[[ $- != *i* ]] && return
PS1='[\u@\h \W]\$ '
[[ -r /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion
[[ -r /usr/share/astrazen/su-guard.sh ]] && . /usr/share/astrazen/su-guard.sh
