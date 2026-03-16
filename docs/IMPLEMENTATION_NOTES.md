# Arti UNIX socket support plan (SOCKS5 + DNS)

This repository does not currently include Arti source code. The practical
workflow is:

1. Export an Arti checkout as `arti-src/` in this repo root.
2. Build image with `docker build -f docker/Dockerfile .`.
3. Run `scripts/run-eval.sh` inside the container.

## Required code changes in Arti

- Parse `arti proxy -p <value> -d <value>` where value can be:
  - TCP port/address (existing behavior), or
  - Unix path (new behavior), detected by failed numeric parse / absolute/relative path heuristic.
- Implement endpoint abstraction for both SOCKS and DNS listener setup.
- Add Tokio `UnixListener` accept handling in the same service loops used for TCP.
- Ensure unix socket path lifecycle handling:
  - remove stale socket before bind,
  - cleanup on shutdown.
- Verify startup and operation with IPv6 disabled:
  - `sysctl net.ipv6.conf.all.disable_ipv6=1`
  - `sysctl net.ipv6.conf.default.disable_ipv6=1`

## Runtime validation commands

```bash
arti proxy -p /var/run/arti-proxy.sock -d /var/run/arti-dns.sock
curl --socks5 unix:///var/run/arti-proxy.sock -L https://ifconfig.co
socat TCP-LISTEN:1053,fork UNIX-CONNECT:/var/run/arti-dns.sock
# run coredns forwarding to 127.0.0.1:1053 with force_tcp
nslookup google.com 127.0.0.1
```
