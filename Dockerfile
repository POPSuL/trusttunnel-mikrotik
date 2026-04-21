FROM alpine:3.22.4 AS downloader

ARG VERSION=1.0.49
ARG ARCH=aarch64   # или amd64 при локальной сборке

RUN apk add --no-cache curl tar

WORKDIR /tmp

RUN curl -L -o tt.tar.gz \
    https://github.com/TrustTunnel/TrustTunnelClient/releases/download/v${VERSION}/trusttunnel_client-v${VERSION}-linux-${ARCH}.tar.gz \
    && tar -xzvf tt.tar.gz && rm tt.tar.gz

FROM alpine:3.22.4

RUN apk add --no-cache iproute2

WORKDIR /opt/trusttunnel

COPY --from=downloader /tmp/trusttunnel_client*/setup_wizard /opt/trusttunnel
COPY --from=downloader /tmp/trusttunnel_client*/trusttunnel_client /opt/trusttunnel

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh /opt/trusttunnel/trusttunnel_client /opt/trusttunnel/setup_wizard \
    && rm -rf /var/cache/apk/*

ENTRYPOINT ["/entrypoint.sh"]
