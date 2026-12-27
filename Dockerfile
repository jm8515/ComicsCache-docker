# ComicsCache server image (no window). Multi-arch:
#   docker buildx build --platform linux/amd64,linux/arm64 -t comicscache:latest .
# The program's source comes from the main repository. COMICSCACHE_REF picks what to build: a branch or a
# version tag such as v0.1.1. (A branch moves on; add --no-cache to build its newest state.)
FROM rust:1-bookworm AS build
ARG COMICSCACHE_REPO=https://github.com/jm8515/ComicsCache.git
ARG COMICSCACHE_REF=main
# Optional: the exact commit COMICSCACHE_REF should be at. The build stops if it isn't, and a new commit is never
# hidden by the build cache.
ARG COMICSCACHE_COMMIT=
RUN git clone --depth 1 --branch "$COMICSCACHE_REF" "$COMICSCACHE_REPO" /src \
    && if [ -n "$COMICSCACHE_COMMIT" ]; then test "$(git -C /src rev-parse HEAD)" = "$COMICSCACHE_COMMIT"; fi
WORKDIR /src
RUN cargo build --release --locked --no-default-features && strip target/release/comicscache

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates tzdata \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 1000 --home /config comicscache
COPY --from=build /src/target/release/comicscache /usr/local/bin/comicscache
COPY --from=build /src/assets/FONT-LICENSES.txt /usr/share/doc/comicscache/FONT-LICENSES.txt
ENV COMICSCACHE_DATA=/config
VOLUME ["/config"]
EXPOSE 8585 4240
USER comicscache
HEALTHCHECK --interval=60s --timeout=5s CMD ["/bin/sh", "-c", "exec 3<>/dev/tcp/127.0.0.1/8585 && printf 'GET /health HTTP/1.0\r\n\r\n' >&3 && grep -q ok <&3"]
ENTRYPOINT ["comicscache", "--server-only"]
