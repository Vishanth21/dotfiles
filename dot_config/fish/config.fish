set -gx PNPM_HOME "$HOME/.local/share/pnpm"
fish_add_path -g "$PNPM_HOME/bin"

if status is-interactive

    zoxide init fish | source
    starship init fish | source
end

if status is-login
    if test -z "$WAYLAND_DISPLAY"; and test -z "$DISPLAY"; and test "$XDG_VTNR" = 1
        if not set -q NIRI_SESSION_STARTED
            set -gx NIRI_SESSION_STARTED 1
            niri-session
        end
    end
end
