# SmartRecipe Deployment, Backup & Portability Guide

Target architecture under `gbusray.com` DNS zone (root `gbusray.com` & `www.gbusray.com` remain reserved for personal website):

- **DNS, SSL & DDoS Protection:** Cloudflare (`gbusray.com` registered on Spaceship)
- **Frontend (0 TL):** Angular 21 on Cloudflare Pages — **only** `https://smartrecipe.gbusray.com`
- **Backend + CNN + DB:** Docker Compose (`FastAPI` + CPU `EfficientNet-B1` + `PostgreSQL 16`) on GCP Compute Engine `e2-medium` (2 vCPU, 4 GB RAM) behind `https://api.smartrecipe.gbusray.com`
- **Portability:** Move to any VPS or Mac mini + Cloudflare Tunnel with `pg_dump` / `pg_restore` and a single Cloudflare DNS update.

---

## 1. Local Development & Safe Backup Rules

### Start Local Stack
```bash
cd SmartRecipe-Backend
docker compose up -d
.venv/bin/uvicorn app.main:app --reload
```
*(In local `docker-compose.yml`, PostgreSQL binds only to `127.0.0.1:5432` and persists to volume `smartrecipe-backend_smartrecipe_pgdata`.)*

### Take a Verified Backup (`pg_dump`)
```bash
./scripts/backup_db.sh
```
- Creates `backups/smartrecipe_YYYYMMDD_HHMMSS.dump` (PostgreSQL compressed custom format with `--no-owner --no-privileges`).
- Automatically verifies the archive with `pg_restore --list`.
- `backups/` is gitignored — never commit database dumps to GitHub.

### Golden Docker Data-Safety Rules
- **Safe commands:** `docker compose up -d`, `docker compose stop`, `docker compose down`, `docker compose restart db`
- **NEVER run:** `docker compose down -v`, `docker volume rm ...`, or `docker system prune --volumes` (these delete PostgreSQL data!).

---

## 2. Spaceship → Cloudflare DNS & SSL Setup

1. Add `gbusray.com` to Cloudflare (Free plan) and copy the assigned Cloudflare nameservers (`*.ns.cloudflare.com`).
2. In **Spaceship → Domain Manager → `gbusray.com` → Nameservers**, switch to Custom Nameservers and save Cloudflare's nameservers.
3. In Cloudflare **SSL/TLS → Overview**, set encryption mode to **Full (strict)** and enable **Always Use HTTPS**.
4. In Cloudflare **SSL/TLS → Origin Server → Create Certificate**, generate a 15-year Origin Certificate covering `api.smartrecipe.gbusray.com` (or `*.smartrecipe.gbusray.com`).
   - Save the certificate to `deploy/certs/origin.pem` and private key to `deploy/certs/origin.key` on the GCP VM (`chmod 600 deploy/certs/origin.key`).

---

## 3. Cloudflare Pages (Angular 21 Frontend)

1. Cloudflare Dashboard → **Workers & Pages → Create → Pages → Connect to Git** → select `SmartRecipe-Dashboard` (`main`).
2. Configure build settings:
   - **Build command:** `npm run build`
   - **Build output directory:** `dist/smart-recipe-dashboard/browser`
   - **Environment variable:** `NODE_VERSION=22`
3. Attach custom domain under **Pages → Custom domains**:
   - `smartrecipe.gbusray.com` *(leave root `gbusray.com` and `www.gbusray.com` untouched for your personal site)*
4. Production builds automatically use `src/environments/environment.ts` (`https://api.smartrecipe.gbusray.com`) and `public/_redirects` (`/* /index.html 200`) for SPA deep-linking.

---

## 4. GCP Compute Engine (`e2-medium`) Production Deploy

### A. Provision VM & Firewall
- Machine type: `e2-medium` (2 vCPU, 4 GB RAM), **30 GB** Ubuntu 24.04 LTS disk, European region (e.g., `europe-west3`).
- Reserve a **Static External IP** and create a Cloudflare DNS record:
  - `Type: A` | `Name: api.smartrecipe` | `Content: <GCP_STATIC_IP>`
  - *(SSL Note: Cloudflare Free Universal SSL covers `gbusray.com` and 1st-level `*.gbusray.com`. For 2nd-level `api.smartrecipe.gbusray.com`, either use Cloudflare Advanced Certificate Manager for Proxied/Orange Cloud, OR keep `api.smartrecipe` DNS-Only/Grey Cloud and remove the manual `tls /etc/caddy/certs/...` line in `deploy/Caddyfile` so Caddy issues a free automatic Let's Encrypt certificate.)*
- **GCP Firewall rules:**
  - Allow inbound `80` and `443` (ideally restricted to Cloudflare IP ranges) + `22` (SSH restricted to your IP or IAP).
  - Keep `5432` (PostgreSQL) and `8000` (FastAPI) **CLOSED** to the internet.

### B. Prepare VM (Docker + 2 GB Swap)
```bash
# Install Docker & Compose plugin (Ubuntu 24.04)
sudo apt-get update && sudo apt-get install -y ca-certificates curl
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker "$USER"

# Add 2 GB swap as memory safety net on 4 GB RAM
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

### C. Deploy Backend + EfficientNet-B1 + PostgreSQL
```bash
sudo mkdir -p /opt/smartrecipe && sudo chown -R "$USER:$USER" /opt/smartrecipe
git clone https://github.com/gbusray/SmartRecipe-Backend.git /opt/smartrecipe/backend
cd /opt/smartrecipe/backend

cp .env.example .env
# Edit .env: set APP_ENV=production, strong POSTGRES_PASSWORD,
# JWT_SECRET_KEY (openssl rand -hex 32), GEMINI_API_KEY, and
# CORS_ORIGINS=https://smartrecipe.gbusray.com (or keep http://localhost:4200 for local testing)
nano .env
```
Copy your CNN checkpoint and Cloudflare Origin Certs from your Mac via `scp`:
```bash
scp app/models/efficientnet_b1_food101.pth <user>@<GCP_IP>:/opt/smartrecipe/backend/app/models/
scp origin.pem origin.key <user>@<GCP_IP>:/opt/smartrecipe/backend/deploy/certs/
```
Start the production stack:
```bash
cd /opt/smartrecipe/backend
chmod 600 deploy/certs/origin.key
docker compose -f docker-compose.prod.yml --profile vm up -d --build
```

### D. Migrate Local Database to GCP VM
```bash
# On Mac: create fresh backup and transfer to VM
./scripts/backup_db.sh
scp backups/smartrecipe_YYYYMMDD_HHMMSS.dump <user>@<GCP_IP>:/opt/smartrecipe/backend/backups/

# On GCP VM: restore atomically
cd /opt/smartrecipe/backend
./scripts/restore_db.sh backups/smartrecipe_YYYYMMDD_HHMMSS.dump

# Verify live HTTPS health
curl -fsS https://api.smartrecipe.gbusray.com/health
```

### E. Automated Daily Backups (VM Crontab)
```bash
crontab -e
# Run every night at 03:00 (keeps last 14 backups automatically)
0 3 * * * /opt/smartrecipe/backend/scripts/backup_db.sh >> /opt/smartrecipe/backend/backups/cron.log 2>&1
```

---

## 5. Future Migration (VPS or Mac mini + Cloudflare Tunnel)

1. Run `./scripts/backup_db.sh` on the current server and copy the `.dump` file + `.pth` checkpoint + `.env` to the new host.
2. **Fixed-IP VPS:** Run `docker compose -f docker-compose.prod.yml --profile vm up -d --build`, run `./scripts/restore_db.sh`, and update the `api.smartrecipe` `A` record IP in Cloudflare.
3. **Mac mini + Cloudflare Tunnel (zero open ports):**
   - Create a Tunnel in Cloudflare Zero Trust → copy token into `.env` (`CLOUDFLARE_TUNNEL_TOKEN=...`) → add Public Hostname `api.smartrecipe.gbusray.com` pointing to `http://api:8000`.
   - Start with `docker compose -f docker-compose.prod.yml --profile tunnel up -d --build` and run `./scripts/restore_db.sh`.
4. Cloudflare Pages frontend needs **zero changes**.
