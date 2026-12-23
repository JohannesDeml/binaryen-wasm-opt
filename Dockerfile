# Build and runtime stages use the same Debian release, so the binary's glibc matches
FROM rust:1-trixie AS build

RUN USER=root cargo new --bin binaryen-wasm-opt
WORKDIR /binaryen-wasm-opt

COPY ./Cargo.lock ./Cargo.lock
COPY ./Cargo.toml ./Cargo.toml

# Build dependencies only, so this layer is cached between source changes
RUN cargo build --release --locked
RUN rm src/*.rs

COPY ./src ./src

# COPY keeps the original file times, which can be older than the placeholder build.
# Touch main.rs so cargo always rebuilds the real binary.
RUN touch src/main.rs && cargo build --release --locked

FROM debian:trixie-slim

RUN mkdir -p /binaryen/bin
ENV PATH=$PATH:/binaryen/bin

COPY --from=build /binaryen-wasm-opt/target/release/binaryen-wasm-opt .
COPY LICENSE-BINARYEN .
ENV PATH=$PATH:/
RUN chmod +x /binaryen-wasm-opt

ENTRYPOINT ["binaryen-wasm-opt"]
