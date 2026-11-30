function copy --description 'Copy file contents to the clipboard'
    if test (count $argv) -eq 0
        echo "usage: copy <file>..." >&2
        return 1
    end

    command cat -- $argv | wl-copy
end
