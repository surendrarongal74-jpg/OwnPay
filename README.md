<div align="center">

<img src="public/assets/img/logo-light.svg" height="80" alt="AlloraPay" />

### Your payment gateway. Your server. Your data.

Self-hosted, open-source payment gateway for builders, by **Surendra Rongala**.
Part of the **ALLORA** family.

</div>

---

## What is AlloraPay?

**AlloraPay** is a self-hosted payment gateway platform. Run it on your own server, connect the payment providers you need, and give your apps and stores one branded checkout, with every transaction and customer record under your control.

## Features

**Payments & checkout**
- 120+ payment gateway integrations (plugin-based)
- Hosted checkout, payment links, invoices and payment intents
- Refunds with balance-validated reversals
- Multi-currency with automatic conversion

**Multi-brand**
- One owner, many brands (stores), fully isolated
- Per-brand domains, gateways, customers and ledgers
- White-label custom-domain checkout with per-brand logo, colors and CSS

**Security & accounting**
- Double-entry ledger engine (bcmath precision)
- AES-256-GCM PII encryption, Argon2id passwords
- CSRF, strict CSP, rate limiting, SSRF guards
- Staff roles and permissions

**Platform**
- Sandboxed plugin system and hook engine
- REST API (merchant / mobile / admin) and signed webhooks
- Mobile companion app pairing
- Full i18n for admin panel and checkout

## How it works

```mermaid
flowchart LR
    M["Merchant / App"] -->|Create payment| O["AlloraPay Core"]
    O -->|Branded checkout| C["Customer"]
    C -->|Pays via| G["Gateway / UPI / Card"]
    G -->|Callback + webhook| O
    O -->|Verified result + ledger entry| M
```

## Requirements

PHP **8.3+** (`bcmath`, `json`, `mbstring`, `openssl`, `pdo_mysql`, `curl`), MySQL 8 or MariaDB 10.4+, HTTPS recommended.

## Run locally

```bash
git clone https://github.com/surendrarongal74-jpg/OwnPay.git allorapay
cd allorapay
composer install
cp .env.example .env        # set APP_NAME, APP_URL and DB_* values
mysql -u root -p -e "CREATE DATABASE ownpay CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
php -S localhost:8000 -t public
```

Open `http://localhost:8000/install` and finish the setup wizard. Point a production web server's document root at `public/` (an `.htaccess` and `nginx.conf.example` are included).

More docs: [Architecture](docs/ARCHITECTURE.md) · [Features](docs/FEATURES.md) · [Local setup](docs/LOCAL_SETUP.md)

## Webhooks

Outgoing webhooks are signed with an HMAC-SHA256 header (`X-OwnPay-Signature`, kept for compatibility). Verify it on your server before trusting an event.

## Credits & license

AlloraPay is based on [**OwnPay**](https://github.com/own-pay/OwnPay) by the OwnPay contributors, and is distributed under the **GNU Affero General Public License v3.0** (see [LICENSE](LICENSE)). If you run a modified version as a network service, the AGPL requires you to offer its source code to your users.
