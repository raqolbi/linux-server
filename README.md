# A Linux server for two small apps

**English** · [Bahasa Indonesia](README.id.md)

The files behind the series *A Linux Server from Scratch* on [raqolbi.my.id](https://raqolbi.my.id/notes/start/). They run two apps from earlier series on one Ubuntu server:

- **[Notebook](https://github.com/raqolbi/sveltekit-notebook)**, a private notebook (SvelteKit, SQLite)
- **[Scoreboard](https://github.com/raqolbi/go-scoreboard)**, an API for a memory game (Go, PostgreSQL)

[Caddy](https://caddyserver.com/) stands in front of both and takes care of HTTPS. It is the only container with open ports.

## What's inside

```text
compose.yaml            everything that runs on the server
caddy/Caddyfile         which domain goes to which app
notebook/Dockerfile     builds the Notebook image
scoreboard/Dockerfile   builds the Scoreboard image
scripts/backup.sh       copies both databases into backups/
systemd/                the scoreboard as a plain service, without Docker
```

## Run it

You need a server with [Docker](https://docs.docker.com/engine/install/ubuntu/), about 2 GB of memory, and two domain names that point to it.

```sh
git clone https://github.com/raqolbi/linux-server.git
cd linux-server
cp .env.example .env
nano .env                  # your domains and a long random password
docker compose up -d --build
```

`openssl rand -hex 16` makes a good password. Keep `.env` private: `chmod 600 .env`.

## Back up

```sh
./scripts/backup.sh
```

It writes one file per database into `backups/` and keeps the newest 14 of each. Copy them to another machine: a backup on the same disk is lost together with the server.

## License

[MIT](LICENSE)
