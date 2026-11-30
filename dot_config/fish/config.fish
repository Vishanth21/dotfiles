function fish_prompt -d "Write out the prompt"
    # This shows up as USER@HOST /home/user/ >, with the directory colored
    printf '%s@%s %s%s%s > ' $USER $hostname \
        (set_color $fish_color_cwd) (prompt_pwd) (set_color normal)
end

if status is-interactive # Commands to run in interactive sessions can go here

    # No greeting
    set fish_greeting

    zoxide init fish | source
    if not set -q SSH_CONNECTION
        starship init fish | source
    end
end

if status is-login
    if test -z "$DISPLAY"; and test "$XDG_VTNR" = 1
        if not set -q NIRI_SESSION_STARTED
            set -gx NIRI_SESSION_STARTED 1
            exec niri-session
            #exec startx
        end
    end
end

# pnpm
set -gx PNPM_HOME "$HOME/.local/share/pnpm"
if test "$PATH[1]" != "$PNPM_HOME/bin"
    set -gx PATH "$PNPM_HOME/bin" $PATH
end
# pnpm end
