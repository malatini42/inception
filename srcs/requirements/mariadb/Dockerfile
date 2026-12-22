FROM alpine:3.23
RUN apk add --no-cache mariadb mariadb-client
COPY script/configure.sh /usr/local/bin/configure
ENTRYPOINT ["sh", "/usr/local/bin/configure"]
