[[ -o interactive ]] || return

autoload -Uz colors vcs_info
colors

zstyle ':vcs_info:git:*' formats '  %F{#566572}git:%F{#9aabb7}%b%f'
zstyle ':vcs_info:git:*' actionformats '  %F{#566572}git:%F{#9aabb7}%b%F{#aa585f}:%a%f'

function signal_ash_precmd() {
  vcs_info
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd signal_ash_precmd

setopt prompt_subst
PROMPT='%F{#708493}╭─%f %F{#d8dde3}%n%f%F{#566572}@%m%f  %F{#9aabb7}%~%f${vcs_info_msg_0_}
%F{#708493}╰─›%f '
RPROMPT='%F{#566572}%D{%H:%M}%f'

if [[ -t 1 && -z ${SIGNAL_ASH_FETCH_SHOWN:-} ]] && command -v fastfetch >/dev/null 2>&1; then
  export SIGNAL_ASH_FETCH_SHOWN=1
  fastfetch
fi
