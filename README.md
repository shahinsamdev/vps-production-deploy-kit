# Production Linux VPS Deploy Kit

![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Reverse%20Proxy-009639?logo=nginx&logoColor=white)
![SSL](https://img.shields.io/badge/Let's%20Encrypt-Auto%20HTTPS-003A70?logo=letsencrypt&logoColor=white)
![CI/CD](https://img.shields.io/badge/GitHub%20Actions-CI%2FCD-2088FF?logo=githubactions&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

A clean, production-ready template to deploy any containerized web application (Python/FastAPI, Node.js, Go, Next.js, etc.) onto a fresh Ubuntu/Debian Linux VPS with **automatic HTTPS, isolated networks, hardened firewall, automated PostgreSQL backups, and GitHub Actions CI/CD**.

Built for founders, indie hackers, and engineering teams who want reliable self-hosted infrastructure without paying inflated PaaS bills.

---

## Architecture

```mermaid
flowchart LR
    Client["Client / Browser"] -->|HTTPS 443| Nginx["Nginx Reverse Proxy\n(TLS 1.3 + Rate Limit + Gzip)"]
    Certbot["Certbot\n(Auto Renew)"] -.->|SSL Certs| Nginx

    subgraph Frontend["frontend network"]
        Nginx --> App["Web App Container\n(Non-root + Healthcheck)"]
    end

    subgraph Backend["backend network (internal only)"]
        App --> Postgres["PostgreSQL 16\n(Persistent Volume)"]
        App --> Redis["Redis 7\n(Auth + AOF)"]
        Backup["backup-db.sh\n(Daily Cron + Retention)"] -.-> Postgres
    end
```

---

## Key Production Features

- **Zero-Exposure Databases:** PostgreSQL and Redis run on an `internal: true` Docker network — never exposed to the public internet.
- **Automated HTTPS (No Chicken-and-Egg Crash):** `scripts/init-ssl.sh` cleanly bootstraps HTTP, obtains a Let's Encrypt certificate, switches to TLS 1.2/1.3 with HSTS & security headers, and enables automatic 12-hour renewal.
- **Hardened VPS Setup:** `scripts/setup-vps.sh` configures UFW firewall (only ports `22`, `80`, `443`), Fail2Ban for SSH brute-force protection, a non-root `deploy` user, Docker Engine, and swap space.
- **Non-Root Multi-Stage Container:** Sample FastAPI app built with a slim multi-stage `Dockerfile`, non-root user, memory limits, and built-in `/health` endpoint.
- **Rate Limiting & Log Rotation:** Nginx IP rate limiting (`10 req/s`, burst `20`) plus Docker `json-file` log rotation so disk space never fills up silently.
- **Automated PostgreSQL Backups:** `scripts/backup-db.sh` creates compressed `.sql.gz` dumps and automatically prunes backups older than `BACKUP_RETENTION_DAYS` (default: 14 days).
- **CI/CD Pipeline:** GitHub Actions validates `docker-compose.yml`, builds the image, checks shell scripts on every PR, and deploys via SSH with healthcheck verification on push to `main`.

---

## Project Structure

```text
.
├── .github/workflows/
│   └── deploy.yml                  # CI validation + SSH auto-deploy
├── app/
│   ├── Dockerfile                  # Multi-stage non-root container
│   ├── main.py                     # Sample FastAPI app with /health
│   └── requirements.txt
├── nginx/
│   ├── nginx.conf                  # Gzip, rate limiting, logging
│   └── conf.d/
│       ├── app-http.conf.template  # Bootstrap HTTP config for ACME
│       └── app.conf.template       # Production HTTPS + security headers
├── scripts/
│   ├── setup-vps.sh                # Fresh VPS hardening + Docker install
│   ├── init-ssl.sh                 # Let's Encrypt bootstrap & HTTPS switch
│   ├── deploy.sh                   # Rolling update + healthcheck verify
│   └── backup-db.sh                # Compressed pg_dump + retention cleanup
├── docker-compose.yml
└── .env.example
```

---

## Quick Start

### 1. Harden a Fresh Ubuntu/Debian VPS (run as root)
```bash
sudo bash scripts/setup-vps.sh
```

### 2. Configure Environment
Switch to the `deploy` user, clone this repository, and create `.env`:
```bash
cp .env.example .env
nano .env
```
Update `DOMAIN`, `CERTBOT_EMAIL`, `POSTGRES_PASSWORD`, and `REDIS_PASSWORD`.

### 3. Launch Stack & Enable Automatic HTTPS
Make sure your domain's DNS `A` record points to your VPS IP, then run:
```bash
bash scripts/init-ssl.sh
```
Verify the deployment:
```bash
curl https://your-domain.com/health
# {"status":"ok"}
```

### 4. Schedule Daily Database Backups
```bash
crontab -e
```
Add:
```cron
0 3 * * * cd /home/deploy/vps-production-deploy-kit && bash scripts/backup-db.sh >> /var/log/db-backup.log 2>&1
```

### 5. Enable GitHub Actions Auto-Deploy
Add these secrets under **Settings → Secrets and variables → Actions**:
- `VPS_HOST` — Server IP or hostname
- `VPS_USER` — `deploy`
- `VPS_SSH_KEY` — Private SSH key for `deploy`
- `VPS_APP_DIR` — Path to the cloned repo on your VPS (e.g. `/home/deploy/vps-production-deploy-kit`)

---

## Adapting to Your Own App

Replace the `./app` directory with your own Node.js, Go, Python, or Next.js service (exposing port `8000` or updating the port in `nginx/conf.d/*.template`), keep the `/health` endpoint, and deploy with the exact same pipeline.

---

## Need Help Deploying Your App?

If you need a fast, clean production deployment (Docker, Nginx/SSL, VPS hardening, PostgreSQL/Redis setup, or GitHub Actions CI/CD), feel free to reach out:

- **Email:** `shahinsamdev@gmail.com`

---

## License

MIT License — see [LICENSE](LICENSE) for details.
