FROM debian:bookworm-slim

# Install required network tools and SSH client
RUN apt-get update && apt-get install -y \
    curl \
    iproute2 \
    iputils-ping \
    dnsutils \
    ca-certificates \
    procps \
    openssh-client \
    && rm -rf /var/lib/apt/lists/* 

# Install Pangolin client
RUN curl -fsSL https://static.pangolin.net/get-cli.sh | bash

# Setup entrypoint
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Ensure the container starts with our custom script
ENTRYPOINT ["/entrypoint.sh"]