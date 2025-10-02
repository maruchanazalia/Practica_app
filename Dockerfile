FROM node:20-alpine AS node-deps

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm config set registry https://registry.npmmirror.com && \
    npm install --fetch-timeout 600000

COPY . ./

FROM php:8.2-fpm-alpine

RUN apk add --no-cache \
    bash \
    curl \
    libpng \
    libjpeg-turbo \
    libwebp \
    libzip \
    zip \
    unzip \
    git \
    icu-dev \
    oniguruma-dev \
    postgresql-dev \
    mysql-client \
    chromium \
    chromium-chromedriver \
    xvfb \
    nodejs \
    npm \
    && docker-php-ext-install pdo pdo_mysql pdo_pgsql intl zip opcache

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

WORKDIR /var/www

COPY . .

COPY --from=node-deps /app/node_modules ./node_modules

RUN npm run build

RUN composer install --optimize-autoloader --no-dev

RUN chown -R www-data:www-data /var/www

EXPOSE 9000
CMD ["php-fpm"]