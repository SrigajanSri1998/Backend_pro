FROM rust:1.76-bookworm AS builder
WORKDIR /work

# Copy an Arti checkout from build context.
# Expected layout: ./arti-src/<arti repository files>
COPY arti-src/ /work/arti/
COPY patches/0001-unix-sockets-proxy-dns.patch /work/

WORKDIR /work/arti
RUN git apply /work/0001-unix-sockets-proxy-dns.patch \
 && cargo build --release -p arti

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl socat dnsutils procps \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /work/arti/target/release/arti /usr/local/bin/arti
ENTRYPOINT ["/usr/local/bin/arti"]
