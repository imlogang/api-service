FROM scratch
COPY target/api-service /api-service
USER 65532:65532
ENTRYPOINT ["/api-service"]
