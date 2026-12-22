# The runtime of the site: Apache (public/.htaccess) with PHP. The code is not part of the image, compose.yaml mounts it.
# Another PHP version for a comparison: PHP=8.5 docker compose up -d --build app
ARG PHP=8.6

FROM composer:2 AS composer

FROM php:${PHP}-apache

COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/local/bin/

RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/* \
    && install-php-extensions intl mbstring pdo_mysql zip \
    && a2enmod rewrite headers \
    && cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini" \
    # $_ENV carries the variables from compose.yaml, otherwise .env.local would win over them
    && echo 'variables_order = EGPCS' > "$PHP_INI_DIR/conf.d/app.ini"

COPY docker/apache-vhost.conf /etc/apache2/sites-available/000-default.conf

ENV COMPOSER_ALLOW_SUPERUSER=1
WORKDIR /app
