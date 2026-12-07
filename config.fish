function add_path
    set -l path $argv
    if not contains $path $PATH
        set -gx --prepend PATH $path
    end
end

function test_add_path
    set -l path $argv
    if test -d $path
        add_path $path
    end
end

function add_complete
    set -l path $argv
    if not contains $path $fish_complete_path
        set -gx --prepend fish_complete_path $path
    end
end

function test_add_complete
    set -l path $argv
    if test -d $path
        add_complete $path
    end
end

function add_functions
    set -l path $argv
    if not contains $path $fish_function_path
        set -gx --prepend fish_function_path $path
    end
end

function test_add_functions
    set -l path $argv
    if test -d $path
        add_functions $path
    end
end

function test_create_dir -a dir_path
    if not test -d $dir_path
        mkdir -p $dir_path
        chmod 0755 $dir_path
    end
end

# fisher installs plugins outside ~/.config/fish: chezmoi treats subdirectories of
# this repo as exact and would delete plugin files on every apply.
set -gx fisher_path $HOME/.local/share/fisher
add_functions $fisher_path/functions
add_complete $fisher_path/completions
for _file in $fisher_path/conf.d/*.fish
    source $_file
end
set --erase _file

# Set ulimits
if test (uname) = Darwin
    ulimit -n 200000
    ulimit -u 2048
end

test_add_path /opt/homebrew/bin
test_add_functions /opt/homebrew/share/fish/functions
test_add_functions /opt/homebrew/share/fish/vendor_functions.d
test_add_complete /opt/homebrew/share/fish/completions
test_add_complete /opt/homebrew/share/fish/vendor_completions.d

# Environment Config
set -gx fish_term24bit 1
set -gx XDG_CONFIG_HOME "$HOME/.config"
set -gx XDG_CACHE_HOME "$HOME/.cache"

set -g _user_paths \
    /usr/local/bin \
    /usr/local/cuda-13.0/bin \
    /opt/homebrew/opt/coreutils/libexec/gnubin \
    /opt/homebrew/opt/coreutils/bin \
    /opt/homebrew/sbin \
    /opt/homebrew/bin \
    $HOME/.krew/bin \
    $HOME/.local/bin \
    $HOME/.cargo/bin \
    $HOME/bin \
    $HOME/.deno/bin \
    $HOME/Library/pnpm \
    $HOME/.local/share/pnpm \
    $HOME/.opencode/bin \
    $HOME/.local/share/ovftool \
    $HOME/.npm-global/bin \
    $HOME/.bun/bin \
    $HOME/.cache/.bun/bin \
    $HOME/.headroom/bin \
    $HOME/.atuin/bin \
    /opt/homebrew/opt/krb5/bin \
    /opt/homebrew/opt/krb5/sbin \
    /opt/local/bin
for _path in $_user_paths
    test_add_path $_path
end
set --erase _user_paths

# Runtimes and dev tools (python, node, go, ...) come from mise.
command -q mise; and mise activate fish | source

# Local environment config
direnv hook fish | source

status --is-interactive; and begin
    set -gx COLORTERM truecolor
    set -gx TERM xterm-256color

    # Fish Config
    fish_config theme choose "Dracula Official"
    set -U fish_greeting ""

    # Plugins
    zoxide init fish | source
    thefuck --alias | source
    starship init fish | source
    fzf --fish | source
    eval (batpipe)
    atuin init fish | source

    # Aliases
    if command -v bat &>/dev/null
        alias cat bat
    else if command -v batcat &>/dev/null
        alias cat batcat
        alias bat batcat
    end
    alias du dust
    alias g git
    alias vim nvim
    alias vi nvim
    alias diff batdiff
    alias gd batdiff
    alias ":q" exit
    alias k kubectl
    alias kctl kubectl
    alias bgrep batgrep
    alias bwatch batwatch
    alias find bfs
    alias cd z
    alias '..' 'z ..'
    alias ls 'eza --oneline --follow-symlinks --hyperlink --modified --group --mounts --octal-permissions --sort=name --color=always --icons=always --classify=always --group-directories-first'
    alias la 'eza --oneline --follow-symlinks --hyperlink --header --modified --group --mounts --octal-permissions --sort=name --color=always --icons=always --classify=always --time-style=long-iso --git --git-repos --show-symlinks --group-directories-first --long --all'
    alias esp ". $HOME/esp/esp-idf/export.fish"
    alias note "nvim -c ':ObsidianToday<CR>'"
    alias vimdiff "nvim -d"
    alias bathelp "bat --plain --language=help"

    if test -e "$HOME/.local/bin/headroom"
        if type -q claude
            alias cclaude (which claude)
        end
        alias claude 'headroom wrap claude --memory --code-graph --serena'
        if type -q codex
            alias ccodex (which codex)
        end
        alias codex 'headroom wrap codex --code-graph --serena'
        if type -q copilot
            alias ccopilot (which copilot)
        end
        alias copilot 'headroom wrap copilot --subscription --memory'
    end

    # Less config
    set -gx LESS '-GiRF --use-color'
    set -gx LESS_TERMCAP_mb (set_color --bold red)
    set -gx LESS_TERMCAP_md (set_color --bold magenta)
    set -gx LESS_TERMCAP_me (set_color normal)
    set -gx LESS_TERMCAP_se (set_color normal)
    set -gx LESS_TERMCAP_so (set_color --bold cyan)
    set -gx LESS_TERMCAP_ue (set_color normal)
    set -gx LESS_TERMCAP_us (set_color --bold yellow)

    # from https://docs.brew.sh/Manpage#environment
    set -gx HOMEBREW_AUTO_UPDATE_SECS 3600
    set -gx HOMEBREW_API_AUTO_UPDATE_SECS 450
    set -gx HOMEBREW_BAT 1
    set -gx HOMEBREW_BAT_CONFIG_PATH "$HOME/.config/bat/config"
    set -gx HOMEBREW_BAT_THEME Dracula
    set -gx HOMEBREW_CLEANUP_MAX_AGE_DAYS 10
    set -gx HOMEBREW_CLEANUP_PERIODIC_FULL_DAYS 5
    set -gx HOMEBREW_COLOR 1
    set -gx HOMEBREW_EDITOR nvim
    set -gx HOMEBREW_FAIL_LOG_LINES 1000

    # Just Config
    set -gx JUST_HIGHLIGHT true
    set -gx JUST_TIMESTAMP true
    set -gx JUST_TIMESTAMP_FORMAT "%Y-%m-%d %H:%M:%S"
    set -gx JUST_UNSTABLE true

    # Jenkins Credentials
    if test -d $HOME/.config/jenkins
        source $HOME/.config/jenkins/creds.fish
    end

    # FZF Config
    # from https://github.com/PatrickF1/fzf.fish#change-fzf-options-for-a-specific-command
    set -gx fzf_preview_dir_cmd eza --all --follow-symlinks --sort=name --color=always --icons=always --classify=always --show-symlinks --oneline
    set -gx fzf_preview_file_cmd bat --style=numbers
    set -gx fzf_fd_opts --hidden --max-depth 5
    set -gx fzf_git_log_format "format:'%C(blue)%h%C(reset) - %C(green)(%ar)%C(reset) %s %C(italic)- %an%C(reset)%C(magenta bold)%d%C(reset)'"
    set -gx fzf_diff_highlighter delta --paging=never --width=20
    set -gx fzf_history_time_format "%Y-%m-%d %H:%M:%S"

    # franciscolourenco/done config
    set -gx __done_min_cmd_duration 3000 # milliseconds
    set -gx __done_exclude "^git (?!push|pull|fetch)" "^vi" "^vim" "^nvim" "^cd" "^ls" "^eza" "^bat" "^batdiff" "^bgrep" "^bwatch" "^dust" "^du" "^ssh" "^watch" "^cat" "^fzf" "^starship" "^atuin" "^thefuck" "^zoxide" "^batman"
    if test (uname -s) = Darwin
        set -gx __done_notification_command "notify --title \"\$title\" --message \"\$message\" --group \"\$sender\" --exit-status \$exit_status"
        set -gx __done_allow_nongraphical 1
    else if test (uname -s) = Linux
        set -gx __done_notification_urgency_level normal
        set -gx __done_notification_urgency_level_failure critical
        set -gx __done_notification_duration 5000
    end

    # from https://github.com/eth-p/bat-extras/blob/master/doc/batdiff.md
    # from https://github.com/sharkdp/bat?tab=readme-ov-file#customization
    set -gx BATDIFF_USE_DELTA true
    set -gx BAT_THEME Dracula
    set -gx BATPIPE color

    # 1Password config
    if test -e "$HOME/.config/op/plugins.sh"
        source "$HOME/.config/op/plugins.sh"
    end

    source ~/.gnupg/gpg.fish

    # Enable vi mode
    set -g fish_key_bindings fish_vi_key_bindings
    fish_vi_key_bindings
end

# GCloud paths
if test -f $HOME/.gcloud/path.fish.inc
    source $HOME/.gcloud/path.fish.inc
end

# UV options
set -gx UV_PYTHON_PREFERENCE only-managed
set -gx UV_LINK_MODE symlink
set -gx UV_PRERELEASE if-necessary

# Override apptainer for macOS
if test (uname) = Darwin
    alias apptainer "limactl shell apptainer"
end

# Environment Config
set -g fish_term24bit 1
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx PAGER less
set -gx MANPAGER less

# XDG paths
if set -q XDG_CONFIG_HOME
    set -gx XDG_CONFIG_HOME "$XDG_CONFIG_HOME"
else
    set -gx XDG_CONFIG_HOME "$HOME/.config"
end
if set -q XDG_CACHE_HOME
    set -gx XDG_CACHE_HOME "$XDG_CACHE_HOME"
else
    set -gx XDG_CACHE_HOME "$HOME/.cache"
end
if set -q XDG_DATA_HOME
    set -gx XDG_DATA_HOME "$XDG_DATA_HOME"
else
    set -gx XDG_DATA_HOME "$HOME/.local/share"
end
if set -q XDG_STATE_HOME
    set -gx XDG_STATE_HOME "$XDG_STATE_HOME"
else
    set -gx XDG_STATE_HOME "$HOME/.local/state"
end
test_create_dir $XDG_CONFIG_HOME
test_create_dir $XDG_CACHE_HOME
test_create_dir $XDG_DATA_HOME
test_create_dir $XDG_STATE_HOME

# pnpm
if test -d "$HOME/Library/pnpm"
    set -gx PNPM_HOME "$HOME/Library/pnpm"
else if test -d "$HOME/.local/share/pnpm"
    set -gx PNPM_HOME "$HOME/.local/share/pnpm"
end
if not string match -q -- "$PNPM_HOME/bin" $PATH
    set -gx PATH "$PNPM_HOME/bin" $PATH
end
# pnpm end
