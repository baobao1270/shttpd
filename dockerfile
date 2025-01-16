FROM    alpine:3.21
COPY    shttpd /app/shttpd
RUN     adduser -Du    1000 -h /www   shttpd       && \
        chown   -R     shttpd:shttpd  /app         && \
        chmod   -R     544            /app/shttpd  && \
        mkdir   -pm    700            /www         && \
        chown   -R     shttpd:shttpd  /www         && \
        apk add --no-cache bash socat
USER    shttpd
WORKDIR /www
ENV     LISTEN_PORT=3000
EXPOSE  3000
CMD     ["/app/shttpd"]