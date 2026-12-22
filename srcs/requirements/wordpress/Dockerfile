FROM alpine:3.23 AS sources
RUN apk add --no-cache curl unzip
RUN set -eu; curl -fsSL --retry 3 https://downloads.wordpress.org/release/fr_FR/wordpress-7.2.zip -o core.zip; \
    echo '4d95b52052f0a60e65d58a993e28c9013f41073e8676e411a8d0802171405fdf  core.zip' | sha256sum -c -; \
    unzip -q core.zip -d /opt
RUN set -eu; curl -fsSL --retry 3 https://downloads.wordpress.org/theme/inspiro.2.3.7.zip -o theme.zip; \
    echo 'b5800887ef379dda40860988976cee0689e951469b9e85555fcfd193857ab3cc  theme.zip' | sha256sum -c -; \
    unzip -q theme.zip -d /opt/wordpress/wp-content/themes
RUN set -eu; curl -fsSL --retry 3 https://github.com/wp-cli/wp-cli/releases/download/v3.0.1/wp-cli-3.0.1.phar -o /opt/wp; \
    echo '9fa301a5a49818abc77f5a0c70656978487cefc53150c1abc3ac2562d733a161  /opt/wp' | sha256sum -c -; \
    chmod +x /opt/wp

FROM alpine:3.23
RUN apk add --no-cache php84 php84-fpm php84-phar php84-mysqli php84-mbstring php84-curl \
    php84-openssl php84-iconv php84-xml php84-dom php84-tokenizer php84-simplexml php84-zip \
    php84-gd php84-ctype php84-session php84-fileinfo php84-sodium php84-intl php84-opcache \
    php84-xmlreader php84-xmlwriter php84-exif fcgi su-exec && \
    adduser -S -G www-data -h /home/site site && ln -sf /usr/bin/php84 /usr/bin/php
COPY --from=sources /opt/wp /usr/local/bin/wp
COPY --from=sources /opt/wordpress /opt/wordpress
COPY conf/www.conf /etc/php84/php-fpm.d/www.conf
COPY script/configure.sh /usr/local/bin/configure
WORKDIR /var/www/html
ENTRYPOINT ["sh", "/usr/local/bin/configure"]
