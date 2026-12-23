# A Linux server for two small apps

**English** · [Bahasa Indonesia](README.id.md)

The files behind the series *[A Linux Server from Scratch](https://raqolbi.my.id/notes/linux-server-from-scratch/)*. They run two apps from earlier series on one Ubuntu server:

- **[Notebook](https://github.com/raqolbi/sveltekit-notebook)**, a private notebook (SvelteKit, SQLite)
- **[Scoreboard](https://github.com/raqolbi/go-scoreboard)**, an API for a memory game (Go, PostgreSQL)

[Caddy](https://caddyserver.com/) stands in front of both and takes care of HTTPS. It is the only container with open ports.

## What's inside

```text
compose.yaml                   everything that runs on the server
caddy/Caddyfile                which domain goes to which app
notebook/Dockerfile            builds the Notebook image
scoreboard/Dockerfile          builds the Scoreboard image
scripts/backup.sh              copies both databases into backups/
scripts/deploy.sh              switches to the images of one commit, or back
scripts/check.sh               speaks up when something needs attention
systemd/server-backup.*        runs the backup every night
systemd/server-check.*         runs the check every ten minutes
docker/daemon.json             keeps the logs of containers small
.github/workflows/deploy.yml   builds the images and tells the server
```

Two files in `systemd/` belong to the first half of the series, before Docker: `hello.service` and `scoreboard.service` with its `env.example`.

Each part of the series that changes a file has a tag, `part-08` to `part-23`.

## Run it

You need a server with [Docker](https://docs.docker.com/engine/install/ubuntu/), about 2 GB of memory, and two domain names that point to it.

```sh
git clone https://github.com/raqolbi/linux-server.git server
cd server
cp .env.example .env
chmod 600 .env
nano .env                  # your domains and a long random password
docker compose up -d
```

`openssl rand -hex 24` makes a good password. Without domains, use names ending in `.internal` and put them in `/etc/hosts`: Caddy then signs the certificates itself.

## Back up

```sh
./scripts/backup.sh
```

It writes one file per database into `backups/` and keeps the newest 14 of each. Copy them to another machine: a backup on the same disk is lost together with the server. The [part about backups](https://raqolbi.my.id/notes/linux-server-backups/) shows how to restore them.

The scripts and timers expect the folder at `/home/ubuntu/server`.

## License

[MIT](LICENSE)
