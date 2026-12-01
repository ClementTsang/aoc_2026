FROM docker.io/dyalog/dyalog@sha256:d9c0dda7c53b3505b726a41709d5136ddcf15a441fdf572e2c439c69602ceb32

USER root
ENV DEBIAN_FRONTEND=noninteractive

# Install standard dev tools
RUN apt-get update && apt-get install -y \
    sudo

# Create a non-root user for VS Code
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN if id -u $USER_UID >/dev/null 2>&1; then userdel -f $(id -un $USER_UID); fi \
    && groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME -s /bin/bash \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

USER $USERNAME
