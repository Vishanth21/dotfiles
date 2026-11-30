function pg
    set -l url 'https://paste.c-net.org/'

    if test (count $argv) -gt 0
        for arg in $argv
            curl -s "$url"(basename "$arg")
        end
    else
        while read -l arg
            curl -s "$url"(basename "$arg")
        end
    end
end
