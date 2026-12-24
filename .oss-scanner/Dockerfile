# Test image for security scanners. The action downloads the CLI from GitHub Releases; the tests in
# tests/run.sh replace curl and gh with stubs, so they run with no network:
#   docker build -f .oss-scanner/Dockerfile -t oss-setup .
#   docker run --rm --network none oss-setup
FROM debian:bookworm-slim

RUN apt-get update -q \
    && apt-get install -y -q --no-install-recommends bash coreutils gawk tar gzip unzip grep \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .
CMD ["bash", "tests/run.sh"]
