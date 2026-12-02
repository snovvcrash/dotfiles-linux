# -*- sh -*-

# Fit inline fzf windows into the space below the prompt (tmux only).
# A zsh function shadows the fzf binary, so every interactive call -
# including hardcoded '--height=~30%' one-liners and fzf's own widgets -
# gets a height that never overflows the pane. Overflow is what pushes
# fzf frames into tmux scrollback, where they can't be erased on exit.

fzf() {
  emulate -L zsh

  # passthrough: not in tmux, or non-UI invocations
  if [[ -z $TMUX ]] || (( ${argv[(I)--filter*]} || ${argv[(I)--version]} || ${argv[(I)--help*]} )); then
    command fzf "$@"
    return
  fi

  local -a pos=(${(s: :)$(tmux display-message -p '#{cursor_y} #{pane_height}' 2>/dev/null)})
  if (( ${#pos} == 2 && pos[2] > pos[1] + 1 )); then
    integer cap=$(( pos[2] - pos[1] - 1 ))   # free rows below the input line
    integer ceiling=$(( pos[2] * 30 / 100 )) # 30% ceiling for large panes
    (( ceiling < 10 )) && ceiling=10         # never starve small panes
    (( cap > ceiling )) && cap=$ceiling
    (( cap < 4 )) && cap=4

    # replace any inline --height with one that always fits
    local -a out=()
    local i a
    for (( i = 1; i <= $#; i++ )); do
      a=$argv[i]
      if [[ $a == --height=* ]]; then
        continue
      elif [[ $a == --height ]]; then
        (( i++ ))
      else
        out+=( "$a" )
      fi
    done
    out+=( "--height=~${cap}" )
    command fzf "${out[@]}"
    return
  fi

  command fzf "$@"
}
