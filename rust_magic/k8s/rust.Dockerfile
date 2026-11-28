# Dockerfile for the lifted Rust app produced by rust-anything (`java-app/rust/app`)
FROM rust:1-alpine AS build
RUN apk add --no-cache musl-dev
WORKDIR /app
COPY . .
RUN cargo build --release

FROM alpine:3.21
WORKDIR /app
COPY --from=build /app/target/release/docker /usr/local/bin/rust-magic-rust
EXPOSE 8080
ENV PORT=8080
ENTRYPOINT ["rust-magic-rust"]
