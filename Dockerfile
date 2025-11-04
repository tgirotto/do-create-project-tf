FROM alpine:3.20

# Install dependencies: OpenTofu, curl, jq, unzip
RUN apk add --no-cache curl jq unzip ca-certificates

# Install OpenTofu
RUN cd /tmp && \
    curl -sSL https://github.com/opentofu/opentofu/releases/download/v1.8.2/tofu_1.8.2_linux_amd64.zip -o tofu.zip && \
    unzip tofu.zip && \
    mv tofu /usr/local/bin/tofu && \
    chmod +x /usr/local/bin/tofu && \
    rm tofu.zip && \
    tofu version

WORKDIR /app
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]
