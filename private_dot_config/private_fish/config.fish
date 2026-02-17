if status is-interactive
    # Commands to run in interactive sessions can go here
    abbr -a -- k kubectl
    abbr -a -- p ps aux
    abbr -a -- up cd ..
    abbr -a -- hd hexdump -C

    alias tailscale '/Applications/Tailscale.app/Contents/MacOS/Tailscale'

    set -gx PATH /opt/homebrew/bin $PATH
    set -gx PATH /opt/homebrew/sbin $PATH
    set -gx PATH /Users/jerryluo/go/bin $PATH
    set -gx PATH /usr/local/go/bin $PATH
    set -gx PATH /usr/local/bin $PATH
    set -gx PATH /Users/jerryluo/.local/share/google-cloud-sdk/bin $PATH
    set -gx PATH /Users/jerryluo/scripts $PATH
    set -gx PATH /Users/jerryluo/.cargo/bin $PATH
    set -gx PATH /Users/jerryluo/.local/bin $PATH
    set -gx PATH /Users/jerryluo/.fzf/bin $PATH
    set -gx PATH /Users/jerryluo/Development/devbox $PATH

    set -gx EDITOR nvim
    set -gx SHELL fish

    function l
        eza -la --time-style "+%F %T%z" $argv
    end

    function va
        set -e PYTHONPATH
        source .venv/bin/activate.fish
    end

    function dotfiles
        git --git-dir=$HOME/.dotfiles --work-tree=$HOME $argv
    end

    function fish_prompt
        set -l last_status $status
        set -l stat
        if test $last_status -ne 0
            set stat (set_color red)"[$last_status]"(set_color normal)
        end
        set -g __fish_git_prompt_shorten_branch_len 30
        string join '' \
            $USER '@' $hostname ' ' \
            (set_color blue) (prompt_pwd) (set_color normal) \
            (fish_git_prompt) ' ' \
            $stat
        printf '$ '
    end

    # Added by LM Studio CLI (lms)
    set -gx PATH $PATH /Users/jerryluo/.cache/lm-studio/bin
    # End of LM Studio CLI section


    # Added by LM Studio CLI (lms)
    set -gx PATH $PATH /Users/jerryluo/.lmstudio/bin
    # End of LM Studio CLI section


    # bun
    set --export BUN_INSTALL "$HOME/.bun"
    set --export PATH $BUN_INSTALL/bin $PATH

    # mise
    /Users/jerryluo/.local/bin/mise activate fish | source

    fzf --fish | source

    # Pass $WEZTERM_PANE to WezTerm as a user var so Lua can read it
    if set -q WEZTERM_PANE
        printf "\033]1337;SetUserVar=%s=%s\007" WEZTERM_PANE (printf "%s" "$WEZTERM_PANE" | base64)
    end
end


