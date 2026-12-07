#!/bin/sh
set -e

mkdir -p storage/framework/sessions \
         storage/framework/views \
         storage/framework/cache/data \
         storage/logs \
         bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache

if [ "$DB_CONNECTION" = "mysql" ] || [ "$DB_CONNECTION" = "mariadb" ]; then
    echo "Menunggu database di $DB_HOST:${DB_PORT:-3306} siap..."
    until php -r "
        try {
            new PDO(
                'mysql:host=' . getenv('DB_HOST') . ';port=' . (getenv('DB_PORT') ?: '3306') . ';dbname=' . getenv('DB_DATABASE'),
                getenv('DB_USERNAME'),
                getenv('DB_PASSWORD')
            );
            exit(0);
        } catch (Throwable \$e) {
            exit(1);
        }
    "; do
        sleep 2
    done
    echo "Database siap!"
fi

php artisan storage:link 2>/dev/null || true
php artisan migrate --force

if php -r '
    require "vendor/autoload.php";
    $app = require "bootstrap/app.php";
    $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
    $kategori = Illuminate\Support\Facades\DB::table("tb_kategori")->count();
    $produk = Illuminate\Support\Facades\DB::table("tb_produk")->count();
    exit(($kategori === 0 && $produk === 0) ? 0 : 1);
'; then
    echo "Database masih kosong, menjalankan seeder awal..."
    php artisan db:seed --force
fi

exec apache2-foreground
