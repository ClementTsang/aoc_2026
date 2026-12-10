FROM debian@sha256:3cda3ca472ce45507a5109c6a3907093e24d9ae67d55954c9a07a45665dafba2

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates wget \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash juser
USER juser
WORKDIR /home/juser

RUN curl -fsSL jsoftware.com/download/j9.7/jinstall.sh | sh -s
ENV PATH="/home/juser/j9.7/bin:${PATH}"

WORKDIR /app
ENTRYPOINT ["jconsole"]
