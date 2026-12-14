#!/bin/sh
# Run inside a disposable x86_64 Linux container. All network traffic is loopback.
set -eu
export PATH="/payload:$PATH" PTVR_HOME=/tmp/ptvr
ptvr --version
ptvr wallet create
ptvr node run --listen /ip4/127.0.0.1/udp/17511/quic-v1 > /tmp/node.log 2>&1 &
origin=$!
trap 'cat /tmp/node.log; cat /tmp/relay.log 2>/dev/null || true' EXIT
for n in $(seq 1 80); do test -f "$PTVR_HOME/api.json" && break; sleep 0.2; done
ptvr wallet nickname "Linux node"
until grep -q '^Listening on' /tmp/node.log; do kill -0 "$origin"; sleep 0.1; done
address=$(awk '/^Listening on/{print $3; exit}' /tmp/node.log)
peppertubevr-node --init --home /tmp/relay --peer "$address" >/tmp/relay.log 2>&1 &
relay=$!
for n in $(seq 1 80); do
    if ptvr --home /tmp/relay --json status 2>/dev/null | grep -q '"peers":\["'; then
        ptvr --home /tmp/relay --json relay stats | grep '"relay":true'
        ptvr --home /tmp/relay node stop
        ptvr node stop
        wait "$origin"; wait "$relay"
        echo "PASS Linux CLI, nickname, relay launcher and two-peer QUIC connection"
        exit 0
    fi
    sleep 0.25
done
exit 1
