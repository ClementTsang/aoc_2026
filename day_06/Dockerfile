FROM ubuntu@sha256:158da66495647cbf4d8b6d341dcb76e7d85f97baa4e3e86712817d50692d392c

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl xz-utils gcc make libc6-dev git \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://github.com/diku-dk/futhark/releases/download/v0.29.1/futhark-0.29.1-linux-x86_64.tar.xz" \
    | tar -xJ --strip-components=1 -C /usr/local

WORKDIR /work
ENTRYPOINT ["futhark"]