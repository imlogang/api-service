# The binary is built outside Docker (./do build_binary, or the build-binary
# job in CI, which keeps a warm Go build cache), so this only packages it.
FROM alpine:latest
RUN apk --no-cache upgrade \
    && apk --no-cache add ca-certificates curl
WORKDIR /
COPY target/api-service /api-service
ENTRYPOINT ["/api-service"]
