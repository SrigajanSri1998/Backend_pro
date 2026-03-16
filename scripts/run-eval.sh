#!/usr/bin/env bash
set -euo pipefail

PROXY_SOCK=${PROXY_SOCK:-/var/run/arti-proxy.sock}
DNS_SOCK=${DNS_SOCK:-/var/run/arti-dns.sock}

sysctl net.ipv6.conf.all.disable_ipv6=1
sysctl net.ipv6.conf.default.disable_ipv6=1

rm -f "$PROXY_SOCK" "$DNS_SOCK"
arti proxy -p "$PROXY_SOCK" -d "$DNS_SOCK" &
ARTI_PID=$!
trap 'kill $ARTI_PID 2>/dev/null || true' EXIT

sleep 3

echo "[proxy test]"
curl --socks5 "unix://$PROXY_SOCK" -L https://ifconfig.co

echo "[dns test via socat bridge]"
socat TCP-LISTEN:1053,fork UNIX-CONNECT:"$DNS_SOCK" &
SOCAT_PID=$!
trap 'kill $SOCAT_PID 2>/dev/null || true; kill $ARTI_PID 2>/dev/null || true' EXIT

cat >/tmp/Corefile <<'CORE'
.:53 {
  forward . 127.0.0.1:1053 {
    force_tcp
  }
}
CORE

# Requires coredns binary available in image/host for full test.
echo "Run coredns with /tmp/Corefile then: nslookup google.com 127.0.0.1"
wait $ARTI_PID
