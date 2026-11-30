function pb --description 'paste.c-net.org: raw UUID pastes, redaction, history'
    argparse h/help d/delete v/verbose no-uuid short -- $argv
    or return 1

    if set -q _flag_help
        printf '%s\n' \
            'usage: pb [-v] [--no-uuid | --short] [file ...]' \
            '       pb -d <url> <delete_key>' \
            '' \
            'No args reads stdin. Text files combine; binary files upload separately.' \
            '50 MB limit. Links are raw-readable.' \
            'Detected secrets are redacted by default (Y/Enter); n skips redaction.'
        return 0
    end

    set -l base 'https://paste.c-net.org/'
    set -l hist $HOME/.pb_history
    set -l max 52428800
    set -l temps

    if set -q _flag_delete
        if test (count $argv) -ne 2
            echo 'pb: usage: pb -d <url> <delete_key>' >&2
            return 1
        end
        curl -s -X DELETE -H "X-Delete-Key: $argv[2]" "$argv[1]"
        echo
        return 0
    end

    # Gather inputs.
    set -l files
    set -l labels

    if test (count $argv) -eq 0
        set -l t (mktemp)
        set temps $temps $t
        cat >$t
        set files $t
        set labels ''
    else
        for f in $argv
            if not test -f "$f"
                echo "pb: not a file: $f" >&2
                if test (count $temps) -gt 0
                    rm -f -- $temps
                end
                return 1
            end
            set files $files "$f"
            set labels $labels (basename -- "$f")
        end
    end

    # Check sizes and separate text from binary files.
    set -l texts
    set -l textlabels
    set -l bins
    set -l binlabels
    set -l total_text 0

    for i in (seq 1 (count $files))
        set -l f $files[$i]
        set -l sz (stat -c %s -- "$f")

        if test $sz -gt $max
            echo "pb: over 50 MB, refusing: $f" >&2
            if test (count $temps) -gt 0
                rm -f -- $temps
            end
            return 1
        end

        set -l istext 1
        if test -s "$f"; and not LC_ALL=C grep -qI '^' "$f"
            set istext 0
        end

        if test $istext -eq 1
            set texts $texts "$f"
            set textlabels $textlabels "$labels[$i]"
            set total_text (math $total_text + $sz)
        else
            set bins $bins "$f"
            set binlabels $binlabels "$labels[$i]"
        end
    end

    if test $total_text -gt $max
        echo 'pb: combined text exceeds 50 MB, refusing' >&2
        if test (count $temps) -gt 0
            rm -f -- $temps
        end
        return 1
    end

    # Scan text files with Betterleaks.
    set -l scans
    set -l suspects

    if test (count $texts) -gt 0
        if not command -q betterleaks; or not command -q jq
            echo 'pb: betterleaks and jq are required; aborting' >&2
            if test (count $temps) -gt 0
                rm -f -- $temps
            end
            return 1
        end

        for f in $texts
            set -l scan (mktemp)
            set temps $temps $scan

            if not betterleaks stdin --jsonl --redact --no-banner --no-color --log-level=error --exit-code=0 <"$f" >"$scan"
                echo "pb: Betterleaks scan failed: $f" >&2
                rm -f -- $temps
                return 1
            end

            if not jq -e 'select(.scan.state == "complete")' "$scan" >/dev/null
                echo "pb: incomplete Betterleaks scan: $f" >&2
                rm -f -- $temps
                return 1
            end

            set scans $scans "$scan"
            set suspects $suspects (jq -r 'select(.finding) | "\(.finding.rule_id) (line \(.finding.location.start_line))"' "$scan")
        end
    end

    # Ask before redacting or uploading unchanged.
    if test (count $suspects) -gt 0
        printf '%s\n' $suspects | LC_ALL=C sort -u | head -n 50 >&2

        set -l ans ''
        read -l -P 'replace and upload? (Y/n) ' ans </dev/tty
        set -l read_status $status

        if test $read_status -eq 130
            echo 'pb: cancelled' >&2
            rm -f -- $temps
            return 130
        end

        if test $read_status -ne 0
            set ans ''
        end

        if string match -qi '^n(o)?$' -- "$ans"
            if set -q _flag_verbose
                echo 'pb: uploading without redaction' >&2
            end
        else
            if not command -q python3
                echo 'pb: python3 is required for redaction; aborting' >&2
                rm -f -- $temps
                return 1
            end

            set -l helper ~/.config/fish/functions/pb-redact.py
            if not test -f "$helper"
                echo "pb: redaction helper not found: $helper" >&2
                rm -f -- $temps
                return 1
            end

            set -l redacted_texts
            for i in (seq 1 (count $texts))
                set -l r (mktemp)
                set temps $temps $r

                if not python3 "$helper" "$texts[$i]" "$scans[$i]" >"$r"
                    echo 'pb: redaction failed; aborting' >&2
                    rm -f -- $temps
                    return 1
                end

                set redacted_texts $redacted_texts "$r"
            end

            set texts $redacted_texts
        end
    end

    # Build upload jobs.
    set -l jobs_data
    set -l jobs_name

    if test (count $texts) -eq 1
        set jobs_data $texts[1]
        set jobs_name "$textlabels[1]"
    else if test (count $texts) -gt 1
        set -l c (mktemp)
        set temps $temps $c

        for i in (seq 1 (count $texts))
            printf '===== %s =====\n' "$textlabels[$i]" >>$c
            cat "$texts[$i]" >>$c
            printf '\n' >>$c
        end

        set jobs_data $c
        set jobs_name 'combined.txt'
    end

    for i in (seq 1 (count $bins))
        set jobs_data $jobs_data "$bins[$i]"
        set jobs_name $jobs_name "$binlabels[$i]"
    end

    # Upload.
    set -l hdrs -H 'Accept: application/json, */*'
    if not set -q _flag_no_uuid; and not set -q _flag_short
        set hdrs $hdrs -H 'x-uuid;'
    end

    set -l urls
    set -l failed 0

    for i in (seq 1 (count $jobs_data))
        set -l h $hdrs

        if test -n "$jobs_name[$i]"
            set h $h -H "X-FileName: $jobs_name[$i]"
        end

        set -l resp (curl -s --data-binary @$jobs_data[$i] $h $base)
        set -l url (string match -rg '"url"\s*:\s*"([^"]+)"' -- $resp | string replace -a '\/' '/')
        set -l key (string match -rg '"delete_key"\s*:\s*"([^"]+)"' -- $resp)

        if test -z "$url"
            set url (string trim -- "$resp")
        end

        if not string match -q 'http*://*' -- "$url"
            echo "pb: unexpected server response: $resp" >&2
            set failed 1
            continue
        end

        set urls $urls "$url"
        touch $hist
        chmod 600 $hist
        printf '%s\t%s\t%s\n' (date -Iseconds) "$url" "$key" >>$hist

        if not isatty stdout
            printf '%s\n' "$url"
        end

        if set -q _flag_verbose
            printf 'URL: %s\n' "$url" >&2
            if test -n "$key"
                printf 'Delete key: %s\n' "$key" >&2
                printf "Delete with: pb -d '%s' '%s'\n" "$url" "$key" >&2
            end
        end
    end

    if test (count $urls) -gt 0
        if command -q wl-copy
            printf '%s\n' $urls | wl-copy
        else
            echo 'pb: wl-copy not found; link not copied' >&2
        end
    end

    if test (count $temps) -gt 0
        rm -f -- $temps
    end

    return $failed
end
