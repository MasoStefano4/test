FROM php:8.4-fpm

WORKDIR /var/www/html

RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    nodejs \
    npm \
    libpq-dev

RUN apt-get clean && rm -rf /var/lib/apt/lists/*

RUN docker-php-ext-install pdo pdo_pgsql mbstring exif pcntl bcmath gd

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

COPY . .

RUN git config --global --add safe.directory /var/www/html

RUN chgrp -R www-data /var/www/html/storage \
    && chgrp -R www-data /var/www/html/bootstrap/cache \
    && chmod -R g+w /var/www/html/storage \
    && chmod -R g+w /var/www/html/bootstrap/cache

RUN composer install --no-scripts --no-autoloader
RUN composer dump-autoload

COPY .env.example .env
RUN php artisan key:generate

RUN npm install && npm run build

EXPOSE 9000

CMD ["php-fpm"]