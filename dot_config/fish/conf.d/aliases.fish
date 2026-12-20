if status is-interactive
    alias ls 'eza --icons=auto'
    alias pip 'uv pip'
    alias npm pnpm
    alias pull 'git pull'
    alias push 'git push'
    alias sts 'git status'
    alias ff 'fastfetch --structure-disabled Colors -l none'
    alias icat 'kitten icat'
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias wpb "wl-paste | pb"
    alias code vscodium
    alias wget 'aria2c -x 8 -s 8'
    alias b 'cd -'
    alias strl='/usr/lib/jvm/java-27-openjdk/bin/java -jar $d/Stirling-PDF.jar'
    abbr --add --global c ' clear'
end
