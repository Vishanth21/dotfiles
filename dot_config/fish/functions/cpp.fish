function cpp --description 'Copy absolute path to clipboard'
    if test (count $argv) -ne 1
        echo "usage: cpp <path>" >&2
        return 1
    end

    if not test -e "$argv[1]"
        echo "cpp: no such path: $argv[1]" >&2
        return 1
    end

    set -l abs (path resolve -- "$argv[1]")
    printf '%s' "$abs" | wl-copy
end
