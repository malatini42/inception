FROM alpine:3.23
RUN apk add --no-cache nginx openssl && mkdir -p /run/nginx /etc/nginx/ssl
COPY conf/nginx.conf /etc/nginx/http.d/default.conf
COPY configure.sh /usr/local/bin/configure
ENTRYPOINT ["sh", "/usr/local/bin/configure"]
