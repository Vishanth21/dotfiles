function attend
    jq -n \
                --arg username (secret-tool lookup service attendance_api field srn) \
                --arg password (secret-tool lookup service attendance_api field password) \
                '{username: $username, password: $password}' \
            | curl -s -X POST https://attendanceisallyouneed.vercel.app/api/attendance \
                -H "Content-Type: application/json" \
                --data-binary @- \
            | jq -r '
        .data.attendance
        | group_by(.subject)
        | map(
            (map(.raw_data | split("/") | .[0] | tonumber) | add) as $a
            | (map(.raw_data | split("/") | .[1] | tonumber) | add) as $h
            | (($a - 0.75 * $h) / 0.75 | floor) as $bunks
            | (
                if $bunks >= 0 then
                    ($bunks | tostring)
                else
                    ("-" + (((0.75 * $h - $a) / 0.25) | ceil | tostring))
                end
              ) as $status
            | [
                .[0].subject,
                (((($a / $h) * 1000) | round) / 10 | tostring) + "%",
                ($a | tostring) + "/" + ($h | tostring),
                $status,
                .[0].course_name
              ]
            | @tsv
          )
        | .[]
    ' \
            | column -s \t -t
end
