# Server Linux untuk dua aplikasi kecil

[English](README.md) · **Bahasa Indonesia**

File-file di balik seri *[Server Linux dari Nol](https://raqolbi.my.id/id/notes/linux-server-from-scratch/)*. Isinya menjalankan dua aplikasi dari seri sebelumnya di satu server Ubuntu:

- **[Notebook](https://github.com/raqolbi/sveltekit-notebook)**, buku catatan pribadi (SvelteKit, SQLite)
- **[Scoreboard](https://github.com/raqolbi/go-scoreboard)**, API papan skor untuk game memori (Go, PostgreSQL)

[Caddy](https://caddyserver.com/) berdiri di depan keduanya dan mengurus HTTPS. Ia satu-satunya container yang membuka port.

## Isinya

```text
compose.yaml                   semua yang berjalan di server
caddy/Caddyfile                domain mana menuju aplikasi mana
notebook/Dockerfile            membangun image Notebook
scoreboard/Dockerfile          membangun image Scoreboard
scripts/backup.sh              menyalin kedua database ke backups/
scripts/deploy.sh              beralih ke image dari satu commit, atau mundur
scripts/check.sh               bersuara saat ada yang perlu perhatian
systemd/server-backup.*        menjalankan backup setiap malam
systemd/server-check.*         menjalankan pemeriksaan setiap sepuluh menit
docker/daemon.json             menjaga log container tetap kecil
.github/workflows/deploy.yml   membangun image dan memberi tahu server
```

Dua file di `systemd/` milik paruh pertama seri, sebelum Docker: `hello.service` dan `scoreboard.service` beserta `env.example`-nya.

Setiap bagian seri yang mengubah file punya tag, `part-08` sampai `part-23`.

## Menjalankannya

Anda butuh server dengan [Docker](https://docs.docker.com/engine/install/ubuntu/), memori sekitar 2 GB, dan dua nama domain yang mengarah ke sana.

```sh
git clone https://github.com/raqolbi/linux-server.git server
cd server
cp .env.example .env
chmod 600 .env
nano .env                  # domain Anda dan kata sandi acak yang panjang
docker compose up -d
```

`openssl rand -hex 24` membuat kata sandi yang bagus. Tanpa domain, pakai nama berakhiran `.internal` dan taruh di `/etc/hosts`: Caddy lalu menandatangani sertifikatnya sendiri.

## Backup

```sh
./scripts/backup.sh
```

Ia menulis satu file per database ke `backups/` dan menyimpan 14 yang terbaru dari masing-masing. Salin ke mesin lain: backup di disk yang sama hilang bersama servernya. [Bagian tentang backup](https://raqolbi.my.id/id/notes/linux-server-backups/) menunjukkan cara memulihkannya.

Skrip dan timernya mengharapkan foldernya ada di `/home/ubuntu/server`.

## Lisensi

[MIT](LICENSE)
