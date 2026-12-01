FROM alpine:3.23@sha256:469c9ea410b9215eaee7976ba6c0639039b444be8e5d638f7abbada189971eb2

RUN apk add --no-cache bash socat \
    && adduser -D -u 1000 -h /conf shttpd \
    && install -d -m 0700 -o shttpd -g shttpd /www
COPY --chmod=0555 shttpd /app/shttpd
COPY LICENSE /usr/share/licenses/shttpd/LICENSE

ARG IMAGE_SOURCE=https://github.com/baobao1270/shttpd
ARG IMAGE_VERSION=2.1.1
ARG IMAGE_REVISION=unknown
LABEL org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.description="Pure shell HTTP server" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${IMAGE_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.authors="Joseph Chris <me@josephcz.com>"

USER shttpd
WORKDIR /www
ENV LISTEN_PORT=3000
EXPOSE 3000/tcp
CMD ["/app/shttpd"]
