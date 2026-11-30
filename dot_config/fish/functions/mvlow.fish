function mvlow --description 'Rename files/dirs to lowercase'
    if test (count $argv) -eq 0
        echo "usage: mvlow <path>..." >&2
        return 1
    end

    for f in $argv
        set -l dir  (path dirname -- $f)
        set -l base (path basename -- $f)
        set -l new  (string lower -- $base)
        test "$base" = "$new"; and continue

        set -l target $new
        test "$dir" != "."; and set target "$dir/$new"

        if test -e "$target"
            echo "mvlow: '$target' already exists, skipping '$f'" >&2
            continue
        end

        mv -- "$f" "$target"; and echo "$target"
    end
end
