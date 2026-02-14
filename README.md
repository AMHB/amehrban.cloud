# amehrban.cloud — CV site + CI/CD

Static CV website that deploys to your VPS on every push to `main` via GitHub Actions.

## Quick start

1. **Edit your CV**  
   Update `cv.json` with your name, title, experience, education, skills, and links. The site reads this file and stays in sync.

2. **One-time VPS setup** (see [Server setup](#server-setup) below).

3. **Add GitHub Secrets** (see [GitHub Secrets](#github-secrets)).

4. **Point your domain** at the VPS (see [DNS at Hostinger](#dns-at-hostinger)).

5. Push to `main` → the workflow deploys the site automatically.

---

## Updating the site

- Edit `cv.json` (and optionally `index.html`, `styles.css`, `app.js`).
- Commit and push to the `main` branch.
- GitHub Actions will deploy to your VPS; the site updates in about a minute.

---

## Server setup (one-time on the VPS)

Your VPS: **187.77.96.113**. Domain: **amehrban.cloud**.

### 1. SSH into the VPS

```bash
ssh root@187.77.96.113
# Use your VPS password when prompted.
```

### 2. Create web directory and install Nginx

```bash
mkdir -p /var/www/amehrban.cloud
apt-get update && apt-get install -y nginx
```

### 3. Add Nginx site config

Create `/etc/nginx/sites-available/amehrban.cloud`:

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name amehrban.cloud www.amehrban.cloud;
    root /var/www/amehrban.cloud;
    index index.html;
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

Enable it:

```bash
ln -s /etc/nginx/sites-available/amehrban.cloud /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx
```

### 4. Allow GitHub Actions to deploy (SSH key)

Generate a **deploy key pair** on your own machine (not on the VPS):

```bash
ssh-keygen -t ed25519 -C "github-deploy-amehrban" -f deploy_key -N ""
```

- **Public key** → add to VPS:  
  On the VPS, run:

  ```bash
  mkdir -p ~/.ssh
  echo "PASTE_PUBLIC_KEY_HERE" >> ~/.ssh/authorized_keys
  chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys
  ```

  Paste the contents of `deploy_key.pub` (one line).

- **Private key** → add to GitHub Secrets (see below).  
  Copy the full contents of `deploy_key` (including `-----BEGIN ... KEY-----` and `-----END ... KEY-----`), then delete the key files from your machine:

  ```bash
  rm deploy_key deploy_key.pub
  ```

---

## GitHub Secrets

In your GitHub repo: **Settings → Secrets and variables → Actions → New repository secret.**

Add these:

| Secret name           | Value |
|-----------------------|--------|
| `VPS_SSH_PRIVATE_KEY` | Full contents of the **private** deploy key (the one you used for `authorized_keys` on the VPS). |
| `VPS_HOST`            | `187.77.96.113` |
| `VPS_USER`            | `root` (or the user you SSH as) |
| `VPS_DEPLOY_PATH`     | `/var/www/amehrban.cloud` |

Do **not** put your VPS password in the repo or in workflows. CI/CD uses the SSH key only.

---

## DNS at Hostinger

In the Hostinger panel for **amehrban.cloud**:

1. Open **Domains → amehrban.cloud → DNS / Nameservers**.
2. Add or edit **A** records:
   - **Name:** `@`  → **Value:** `187.77.96.113`
   - **Name:** `www` → **Value:** `187.77.96.113`
3. Save and wait for DNS to propagate (up to 24–48 hours, often a few minutes).

After propagation, `https://amehrban.cloud` and `https://www.amehrban.cloud` will open your site (over HTTP until you add HTTPS; see below).

---

## Optional: HTTPS (recommended)

On the VPS, install Certbot and get a free certificate:

```bash
apt-get install -y certbot python3-certbot-nginx
certbot --nginx -d amehrban.cloud -d www.amehrban.cloud
```

Follow the prompts. Certbot will configure Nginx for HTTPS and set up renewal.

---

## Project layout

- `index.html`, `styles.css`, `app.js` — CV page (driven by `cv.json`).
- `cv.json` — Your data; edit this to update the site.
- `.github/workflows/deploy.yml` — Runs on push to `main`, deploys via SSH/rsync.
- `deploy/` — Nginx config and a one-time setup script for reference; not deployed to the web root.

---

## Troubleshooting

- **Deploy fails with “Permission denied (publickey)”**  
  Check that the **public** deploy key is in `~/.ssh/authorized_keys` on the VPS and that the **private** key is stored in the `VPS_SSH_PRIVATE_KEY` secret (full key, including headers).

- **Site not loading**  
  Confirm Nginx is running (`systemctl status nginx`), the site is enabled, and DNS for `amehrban.cloud` points to `187.77.96.113`.

- **Old content after deploy**  
  Hard refresh (Ctrl+Shift+R) or clear cache; the workflow overwrites files in `VPS_DEPLOY_PATH` on each run.
