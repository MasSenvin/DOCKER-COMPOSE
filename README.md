# 🐳 Laravel Multi-Container Deployment with Docker Compose

![PHP](https://img.shields.io/badge/PHP-Laravel-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![phpMyAdmin](https://img.shields.io/badge/phpMyAdmin-Latest-6C78AF?style=for-the-badge&logo=phpmyadmin&logoColor=white)

Repositori ini berisi konfigurasi orkestrasi *multi-container* menggunakan **Docker Compose** untuk men-deploy aplikasi web **Laravel (TOKO KAMI)** beserta basis data **MySQL 8.0**, **phpMyAdmin**, dan layanan migrasi otomatis.

---

## 👤 Informasi Pengembang

* **Nama:** Agustinus Kevin Yudipratama
* **NIM:** 235314029
* **Mata Kuliah:** Virtualisasi (Laporan UTS 2)
* **Repositori:** [MasSenvin/DOCKER-COMPOSE](https://github.com/MasSenvin/DOCKER-COMPOSE)

---

## 🏗️ Arsitektur Layanan (Services)

| Service Name | Container Name | Image / Build | Port Mapping | Fungsi |
| :--- | :--- | :--- | :--- | :--- |
| `app` | `laravel_app` | Local `Dockerfile` | `8000:80` | Web server utama aplikasi Laravel |
| `db` | `laravel_db` | `mysql:8.0` | `3306:3306` | Database server MySQL |
| `phpmyadmin` | `laravel_phpmyadmin` | `phpmyadmin:latest` | `8080:80` | Antarmuka manajemen database berbasis web |
| `migrate` | `laravel_migrate` | Local `Dockerfile` | - | Eksekusi migrasi skema database otomatis saat *startup* |

---

## 🚀 Langkah-Langkah Deployment

Ikuti tahapan berikut melalui terminal/Command Prompt di dalam direktori utama proyek (`belajar-laravel-main`):

### 1. Clone Repositori & Masuk ke Direktori Proyek
```bash
git clone https://github.com/MasSenvin/DOCKER-COMPOSE.git
cd DOCKER-COMPOSE
```

### 2. Konfigurasi File Environment (`.env`)
Salin berkas `.env.example` menjadi `.env`:
```bash
cp .env.example .env
```
Pastikan konfigurasi koneksi database pada file `.env` sudah disesuaikan dengan layanan Docker Compose:
```env
DB_CONNECTION=mysql
DB_HOST=db
DB_PORT=3306
DB_DATABASE=belajar_laravel
DB_USERNAME=root
DB_PASSWORD=root
```

### 3. Build Image & Jalankan Container
Bangun *image* lokal dan jalankan seluruh *container* di latar belakang (*detached mode*):
```bash
docker compose up -d --build
```
> **Info:** Container `laravel_migrate` akan berjalan otomatis untuk membuat tabel database, kemudian berhenti dengan status `Exited (0)` setelah proses selesai.

### 4. Generate Application Key Laravel
Buat kunci enkripsi aplikasi pada *container* `app`:
```bash
docker compose exec app php artisan key:generate
```

### 5. Migrasi & Seeding Database (Opsional / Manual)
Jika perlu menjalankan ulang migrasi atau mengisi data awal (*seeder*) secara manual:
```bash
docker compose exec app php artisan migrate --seed
```

### 6. Bersihkan & Optimasi Cache
Pastikan Laravel memuat konfigurasi `.env` terbaru tanpa kendala *cache*:
```bash
docker compose exec app php artisan optimize:clear
```

### 7. Cek Status Container & Log
Pastikan seluruh *container* utama berstatus `Up` / `healthy`:
```bash
docker compose ps
```
Untuk memantau *log* aplikasi secara *real-time*:
```bash
docker compose logs -f app
```

---

## 🌐 Akses Aplikasi

Setelah seluruh *container* berjalan, layanan dapat diakses melalui peramban (*browser*) pada alamat berikut:

* **Aplikasi Web Laravel:** [http://localhost:8000](http://localhost:8000)
* **Halaman Produk (Koneksi DB):** [http://localhost:8000/product](http://localhost:8000/product)
* **phpMyAdmin:** [http://localhost:8080](http://localhost:8080)

---


## 🛑 Menghentikan Layanan

Untuk menghentikan dan menghapus *container* tanpa menghapus *volume* database:
```bash
docker compose down
```
