# Server Linux untuk dua aplikasi kecil

[English](README.md) · **Bahasa Indonesia**

File-file di balik seri *Server Linux dari Nol* di [raqolbi.my.id](https://raqolbi.my.id/id/notes/start/). Isinya menjalankan dua aplikasi dari seri sebelumnya di satu server Ubuntu:

- **[Notebook](https://github.com/raqolbi/sveltekit-notebook)**, buku catatan pribadi (SvelteKit, SQLite)
- **[Scoreboard](https://github.com/raqolbi/go-scoreboard)**, API untuk game tebak pasangan (Go, PostgreSQL)

[Caddy](https://caddyserver.com/) berdiri di depan keduanya dan mengurus HTTPS. Hanya container ini yang port-nya terbuka.

## Isinya

```text
compose.yaml            semua yang berjalan di server
caddy/Caddyfile         domain mana menuju aplikasi mana
notebook/Dockerfile     membangun image Notebook
scoreboard/Dockerfile   membangun image Scoreboard
scripts/backup.sh       menyalin kedua database ke backups/
systemd/                papan skor sebagai layanan biasa, tanpa Docker
```

## Menjalankan

Anda butuh server dengan [Docker](https://docs.docker.com/engine/install/ubuntu/), memori sekitar 2 GB, dan dua nama domain yang mengarah ke server itu.

```sh
git clone https://github.com/raqolbi/linux-server.git
cd linux-server
cp .env.example .env
nano .env                  # domain Anda dan kata sandi acak yang panjang
docker compose up -d --build
```

`openssl rand -hex 16` membuat kata sandi yang baik. Jaga kerahasiaan `.env`: `chmod 600 .env`.

## Backup

```sh
./scripts/backup.sh
```

Skrip ini menulis satu file per database ke `backups/` dan menyimpan 14 yang terbaru dari masing-masing. Salin ke mesin lain: backup di disk yang sama ikut hilang bersama servernya.

## Lisensi

[MIT](LICENSE)
