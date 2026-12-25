#!/bin/sh
# Runs the chat as three programs on this computer, a server and two clients that break their
# connections, and compares what they say: chat.sh CHAT_PROGRAM [PORT]
set -eu
dir=$(mktemp -d)
port=${2:-47811}
"$1" server "$port" 2 > "$dir/server" &
server=$!
trap 'kill $server 2>/dev/null || true; rm -rf "$dir"' EXIT
i=0
until grep -q ready "$dir/server"; do
    i=$((i + 1)); [ $i -lt 100 ] || { echo "the server does not start"; exit 1; }
    sleep 0.1
done
"$1" client "$port" Ada > "$dir/ada" & ada=$!
"$1" client "$port" Bob > "$dir/bob" & bob=$!
wait $ada; wait $bob; wait $server
cat "$dir/ada" "$dir/bob" "$dir/server"
for who in ada bob; do grep -q ": 100 lines came back, in order: true, here: [12], connected: 4" "$dir/$who"; done
grep -q "200 lines served" "$dir/server"
