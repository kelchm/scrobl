# The same Debian as the image below, so the binary links against the C
# library it will run with.
FROM rust:1.100.1-slim-trixie@sha256:391b75c3f92c9be38199a8c5b93a4e05394f1b33e288aac99f327706f918a578 AS build
WORKDIR /src
COPY . .
RUN cargo build --locked --release -p scrobl-cli && mkdir /data

FROM gcr.io/distroless/cc-debian13:nonroot@sha256:147226966a55b5d45e282d5c504872f2b0abcc2ef2a3a7eba44f8e175f872bdd
LABEL org.opencontainers.image.source="https://github.com/kelchm/scrobl" \
      org.opencontainers.image.description="Keeps a local SQLite copy of a Last.fm listening history. Unofficial." \
      org.opencontainers.image.licenses="MIT"
COPY --from=build /src/target/release/scrobl /usr/local/bin/scrobl
# Nothing else in the image is written to. A volume Docker creates for
# `/data` takes this owner.
COPY --from=build --chown=1000:1000 /data /data
USER 1000:1000
# SQLite puts its temporary files here when no other directory can be written.
WORKDIR /data
ENTRYPOINT ["/usr/local/bin/scrobl"]
