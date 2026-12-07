# Build Aset Frontend (CSS & JS menggunakan Vite)
FROM node:22-alpine AS frontend
WORKDIR /app

COPY package.json vite.config.js ./
COPY resources ./resources

RUN npm install && npm run build


# Image Utama Aplikasi Laravel (PHP 8.2 + Apache)
FROM php:8.2-apache

# 1. Install paket sistem & ekstensi PHP yang dibutuhkan Laravel dan MySQL
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    unzip \
    libzip-dev \
    libpng-dev \
    libonig-dev \
    && docker-php-ext-install pdo_mysql mbstring zip gd \
    && rm -rf /var/lib/apt/lists/*

# 2. Atur Apache agar mengarah ke folder public/ Laravel & aktifkan mod_rewrite
COPY docker/vhost.conf /etc/apache2/sites-available/000-default.conf
RUN a2enmod rewrite

# 3. Install Composer (manajer paket PHP) dari image resmi Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# 4. Tentukan folder kerja di dalam container
WORKDIR /var/www/html

# 5. Salin kode project Laravel & hasil build frontend dari Tahap 1
COPY . .
COPY --from=frontend /app/public/build ./public/build

# 6. Install dependensi PHP (vendor/) via Composer
RUN composer install --no-interaction --prefer-dist --optimize-autoloader

# 7. Siapkan hak akses folder storage & cache untuk web server (www-data)
RUN mkdir -p storage/framework/sessions storage/framework/views storage/framework/cache/data storage/logs bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache

# 8. Buka port 80 untuk web server Apache
EXPOSE 80

# 9. Jalankan Apache langsung sebagai default
CMD ["apache2-foreground"]
