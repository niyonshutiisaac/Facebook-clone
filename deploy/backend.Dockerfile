# Production Laravel API image: PHP-FPM + Nginx in one Render web service.
FROM php:8.3-fpm-alpine AS app

RUN apk add --no-cache \
      bash curl nginx supervisor mysql-client \
      libzip libpng libjpeg-turbo freetype icu-libs oniguruma \
    && apk add --no-cache --virtual .build-deps \
      $PHPIZE_DEPS libzip-dev libpng-dev libjpeg-turbo-dev freetype-dev icu-dev oniguruma-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" pdo_mysql mbstring zip gd intl bcmath pcntl exif opcache \
    && apk del .build-deps \
    && rm -rf /tmp/pear /var/cache/apk/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html

COPY backend/composer.json ./
RUN composer install --no-dev --no-interaction --prefer-dist --no-scripts

COPY backend/ ./
RUN composer dump-autoload --optimize \
    && php artisan package:discover --ansi \
    && mkdir -p storage/framework/{cache/data,sessions,testing,views} storage/logs storage/app/public bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache

COPY deploy/nginx.conf /etc/nginx/http.d/default.conf
COPY deploy/supervisord.conf /etc/supervisord.conf
COPY deploy/entrypoint.sh /usr/local/bin/render-entrypoint
COPY deploy/php-production.ini /usr/local/etc/php/conf.d/99-production.ini

RUN chmod +x /usr/local/bin/render-entrypoint \
    && mkdir -p /run/nginx /var/log/supervisor \
    && nginx -t

ENV PORT=10000
EXPOSE 10000
ENTRYPOINT ["/usr/local/bin/render-entrypoint"]
CMD ["supervisord", "-c", "/etc/supervisord.conf"]
