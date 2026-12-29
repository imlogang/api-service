#!/usr/bin/env bash
set -eu -o pipefail

# shellcheck disable=SC2034
help_helm_dep_update="Used for updating chart deps"
helm_dep_update() {
  cd ./deploy && helm dependency update && cd ..
}

# shellcheck disable=SC2034
help_run_tests_ci="Run tests in CI"
run_tests_ci() {
  go list ./...  | circleci tests run --command "xargs gotestsum --junitfile junit.xml --format testname -- -v -count=1"
}

# shellcheck disable=SC2034
help_build_binary="Build the linux/amd64 binary into target/api-service (VERSION and BUILD_DATE set the version info)"
build_binary() {
  local version="${VERSION:-dev}"
  local date="${BUILD_DATE:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}"
  mkdir -p target
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build \
      -ldflags "-s -w -X main.Version=${version} -X main.Date=${date}" \
      -o target/api-service \
      ./cmd/main.go
}

# shellcheck disable=SC2034
help_build_image="Build the binary, then the Docker image (tagged imlogang/go-api:\${TAG:-dev})"
build_image() {
  build_binary
  docker build -t "imlogang/go-api:${TAG:-dev}" .
}

help_lint="Run lint"
lint() {
  set -x
  export PATH="$(go env GOPATH)/bin:$PATH"
  local version=2.15.0
  if ! golangci-lint version 2>/dev/null | grep -q "version ${version} "; then
    curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/HEAD/install.sh | sh -s -- -b "$(go env GOPATH)/bin" "v${version}"
  fi
  golangci-lint run
}

list() {
    declare -F | awk '{print $3}'
}

# shellcheck disable=SC2034
help_help="Print help text, or detailed help for a task."
help() {
    local item
    item="${1-}"
    if [ -n "${item}" ]; then
        local help_name
        help_name="help_${item//-/_}"
        echo "${!help_name-}"
        return
    fi

    if [ -z "${DO_HELP_SKIP_INTRO-}" ]; then
        type -t help-text-intro >/dev/null && help-text-intro
    fi
    for item in $(list); do
        local help_name text
        help_name="help_${item//-/_}"
        text="${!help_name-}"
        [ -n "$text" ] && printf "%-30s\t%s\n" "$item" "$(echo "$text" | head -1)"
    done
}

case "${1-}" in
list) list ;;
"" | "help") help "${2-}" ;;
*)
    if ! declare -F "${1}" >/dev/null; then
        printf "Unknown target: %s\n\n" "${1}"
        help
        exit 1
    else
        "$@"
    fi
    ;;
esac