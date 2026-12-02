FROM debian:bookworm-slim AS builder
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential git libffi-dev pkg-config ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/dzaima/CBQN \
    && cd /CBQN \
    && make \
    && make install

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libffi8 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /usr/local/bin/bqn /usr/local/bin/bqn
WORKDIR /app
ENTRYPOINT ["bqn"]
