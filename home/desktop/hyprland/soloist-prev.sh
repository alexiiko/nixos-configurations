#!/usr/bin/env bash
# Previous like a music player: more than 3 s into the song jumps back to its
# start, otherwise to the previous song. Used by the earbuds' triple tap.
set -u
pos=$(soloist ctl now --json | python3 -c '
import json, sys, time
p = json.load(sys.stdin)["position"]
print(int(p["position_ms"] + (time.time() * 1000 - p["timestamp_ms"]) * p["speed"]))
') || pos=0
if [ "$pos" -gt 3000 ]; then soloist ctl seek 0; else soloist ctl prev; fi
