# Deploying the website

**Hosts supported:** Netlify (repo-root `netlify.toml`) or Cloudflare Pages. Both read `public/_headers` and `public/_redirects`. The privacy policy (version 1.1) names **Netlify** as the website host; if you use Cloudflare Pages instead, change that row in `src/pages/privacy.astro`.

## Netlify

1. In Netlify, go to **Add new project → Import an existing project → GitHub** → `Andrew123s/Tuulit`. Name the project **`tuulit`** (the contact form accepts `tuulit.netlify.app`, `tuulit-website.netlify.app` and their deploy previews; another name needs a change to `ALLOWED_ORIGINS` in `backend/worker/src/contact.ts`).
2. Netlify reads `netlify.toml`: base `website`, command `npm run build`, publish `dist`, Node 20. Leave the UI build fields empty. No environment variables are needed.
3. **Domain management → Add a domain** → `tuulit.app`, then add `www.tuulit.app` too. Keep DNS at Namecheap (external DNS) and set in Namecheap → Advanced DNS:

| Type | Host | Value |
|---|---|---|
| A | `@` | `75.2.60.5` (Netlify's load balancer; check the value Netlify shows) |
| CNAME | `www` | `tuulit.netlify.app` |

   Delete the Namecheap parking `A @ 162.255.119.179` and `CNAME www parkingpage.namecheap.com` records. **Keep** the MX, SPF, `brevo-code`, `brevo1/brevo2._domainkey` and `_dmarc` records, or email stops working.
4. When DNS resolves, Netlify issues the Let's Encrypt certificate automatically. Then turn on **Force HTTPS**. `_headers` sends HSTS with `preload`, so only submit the domain to the HSTS preload list once HTTPS works on `tuulit.app` and `www`.

`/privacy`, `/terms` and the other pages are built as `privacy.html` and so on; Netlify serves them at the extensionless URL.

## Cloudflare Pages (alternative)

## Build

```
cd website
npm ci
npm run build        # outputs website/dist (static HTML, CSS, fonts, images)
npm run preview      # optional local check at http://localhost:4321
```

Node 20 or later. There are no environment variables: the site has no secrets. Public settings (owner details, the contact endpoint and store links) live in `website/src/data/site.ts`.

### Option A: Git integration

1. In Cloudflare, go to **Workers & Pages** → **Create** → **Pages** → **Connect to Git** → `Andrew123s/Tuulit`.
2. Enter these settings:

| Setting | Value |
|---|---|
| Production branch | `main` |
| Root directory | `website` |
| Build command | `npm run build` |
| Output directory | `dist` |
| Environment variable | `NODE_VERSION = 20` |

3. Every push to `main` deploys, and pull requests get preview URLs (`*.tuulit-website.pages.dev`). The contact form already accepts these preview URLs.

### Option B: direct upload with Wrangler

```
cd website && npm run build
npx wrangler pages project create tuulit-website --production-branch main   # first time only
npx wrangler pages deploy dist --project-name tuulit-website
```

## After the first deployment

1. Connect the domain: see `NAMECHEAP_DNS_SETUP.md`.
2. In Play Console, set:
   - the privacy policy URL to `https://tuulit.app/privacy`;
   - the account deletion URL to `https://tuulit.app/account-deletion`.
3. When the Play listing is live, set `googlePlayUrl` in `website/src/data/site.ts` and redeploy.

## What `public/_headers` and `public/_redirects` do

- **`_headers`:** HSTS, `nosniff`, a strict referrer policy, a permissions policy, `X-Frame-Options: DENY`, and a Content Security Policy that only allows the site itself plus the contact endpoint. It also sets long-lived caching for fonts and hashed assets.
- **`_redirects`:** permanent redirects from friendly aliases (`/privacy-policy`, `/tos`, `/delete-account`, `/support` …) to the stable URLs.

## Contact form backend

The form posts to the Tuulit Worker endpoint `/v1/contact` (`backend/worker/src/contact.ts`). The Worker setting is `CONTACT_TO` in `wrangler.toml`, which is not a secret. Brevo uses the existing `BREVO_API_KEY` secret. The endpoint was deployed on 2026-11-24.
