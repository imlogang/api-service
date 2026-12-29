FROM alpine:latest
RUN apk --no-cache upgrade \
    && apk --no-cache add ca-certificates curl
WORKDIR /
COPY target/api-service /api-service
ENTRYPOINT ["/api-service"]
