function run_in_bash --description 'Execute current command line in bash'
    set -l cmd (commandline)
    test -n "$cmd"; or return
    # Escape single quotes for bash: ' -> '\''
    set -l escaped (string replace -a "'" "'\\''" -- "$cmd")
    commandline -r "bash -c '$escaped'"
    commandline -f execute
end
