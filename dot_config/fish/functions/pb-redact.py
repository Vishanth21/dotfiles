#!/usr/bin/env python3
import json
import sys
from pathlib import Path

source, scan = map(Path, sys.argv[1:3])
data = source.read_bytes()
lines = data.splitlines(keepends=True)

offsets = []
offset = 0
for line in lines:
    offsets.append(offset)
    offset += len(line)

spans = []
for record in scan.read_text().splitlines():
    finding = json.loads(record).get("finding")
    if not finding:
        continue

    loc = finding["location"]
    start_line, end_line = loc["start_line"], loc["end_line"]

    if not 1 <= start_line <= end_line <= len(lines):
        raise ValueError("Invalid finding line range")

    start = offsets[start_line - 1] + loc["start_column"] - 1
    end = offsets[end_line - 1] + loc["end_column"]

    if not 0 <= start < end <= len(data):
        raise ValueError("Invalid finding byte range")

    spans.append((start, end))

merged = []
for start, end in sorted(spans):
    if merged and start <= merged[-1][1]:
        merged[-1] = (merged[-1][0], max(merged[-1][1], end))
    else:
        merged.append((start, end))

for start, end in reversed(merged):
    data = data[:start] + b"<REDACTED>" + data[end:]

sys.stdout.buffer.write(data)
