function xo --wraps=xdg-open --description 'Open files or URLs with xdg-open'
    for target in $argv
        xdg-open $target &
    end
end
