## site-wide bashrc
if [ -r /etc/bashrc ]; then
  source /etc/bashrc
fi

## give group access
umask 027

## reload bash config
alias reload_bash="source $HOME/.bashrc && echo 'Reloaded: ~/.bashrc'"

## move julia depot to gdata
export JULIA_DEPOT_PATH="/g/data1b/jh2/$USER/.julia"

## helper function
append_to_path() {
  local varname="$1"
  local newpath="$2"
  [ -n "$newpath" ] || return 0 # skip if empty string
  [ -d "$newpath" ] || return 0 # skip if the directory doesnt exist
  local current_value="${!varname}"
  case ":$current_value:" in
    *":$newpath:"*) return 0 ;; # leave unchanged if already in the path
    *) export "$varname=${current_value:+$current_value:}$newpath" ;;
  esac
}

append_to_path PATH "$HOME/bin"
append_to_path PATH "$HOME/.local/bin"
append_to_path LD_LIBRARY_PATH "$HOME/lib"

## interactive shell setup only
if [[ $- == *i* ]]; then
  ## useful modules
  if command -v module >/dev/null 2>&1; then
    module load python3/3.11.0
    module load julia/1.11.0
    module load gcc/12.2.0
  fi

  ## bash history config
  export HISTSIZE=100000
  export HISTFILESIZE=200000
  export HISTCONTROL=ignoreboth:erasedups
  export HISTTIMEFORMAT="%F %T "
  shopt -s histappend
  export PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

  ## configure prompt
  lightblue="\033[38;5;232;48;5;45m"
  green="\e[32m"
  yellow="\033[38;5;232;48;5;220m"
  white_on_red="\033[38;5;255;48;5;160m"
  white="\e[00m"
  parse_git_info() {
    ## return early if not inside a git repo
    if ! git rev-parse --is-inside-work-tree &>/dev/null; then
      echo ""
      return
    fi
    ## local repo folder name (basename of toplevel path)
    local toplevel repo_local
    toplevel=$(git rev-parse --show-toplevel 2>/dev/null) || return
    repo_local=$(basename "$toplevel")
    ## extract remote repo name (basename of remote.origin.url)
    local remote_url remote_name
    remote_url=$(git config --get remote.origin.url 2>/dev/null)
    if [[ -n $remote_url ]]; then
      remote_name=$(basename "$remote_url")
      remote_name=${remote_name%.git}
    fi
    ## normalize names for comparison: lowercase + remove underscores and dashes
    local repo_norm remote_norm
    repo_norm=${repo_local,,}
    repo_norm=${repo_norm//[_-]/}
    remote_norm=${remote_name,,}
    remote_norm=${remote_norm//[_-]/}
    ## decide display name:
    ## show alias form (local->remote) only if normalized names differ
    local repo_display=$repo_local
    if [[ -n $remote_name && $remote_norm != "$repo_norm" ]]; then
      repo_display="$repo_local->$remote_name"
    fi
    ## current branch or tag (fallback to 'detached' if neither)
    local branch
    branch=$( \
      git symbolic-ref --quiet --short HEAD 2>/dev/null || \
      git describe --tags --exact-match 2>/dev/null || \
      echo "detached"
    )
    ## final formatted output
    echo " ($repo_display | $branch)"
  }
  PS1=""
  PS1+="\n\[${lightblue}\] \w \[${white}\]"                # full path
  PS1+="\n\[${green}\]\u\[${white}\]: "                    # username
  PS1+="\[${yellow}\] \W \[${white}\]"                     # current folder name
  PS1+="\[${white_on_red}\]\$(parse_git_info)\[${white}\]" # repo + branch
  PS1+="\n\[${white}\] -> "                                # end symbol
  export PS1

  ## load personal aliases if they exist
  [ -r "$HOME/.bash_aliases" ] && source "$HOME/.bash_aliases"
fi

## .