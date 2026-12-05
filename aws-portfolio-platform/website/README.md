# Portfolio Website

Single-page professional portfolio built with plain HTML5, CSS3 and vanilla JavaScript.
It has no framework, no build step and no backend. It is designed to be served from a
**private Amazon S3 bucket behind CloudFront with Origin Access Control (OAC)**.

## Structure

```
website/
├── index.html        Portfolio: Intro, About, Skills, Experience, Certifications, Contact
├── 404.html          Error page for CloudFront custom error responses
├── robots.txt
├── sitemap.xml
└── assets/
    ├── css/
    │   ├── main.css       Design tokens, layout and components
    │   └── noscript.css   Mobile menu fallback when JavaScript is disabled
    ├── js/
    │   └── main.js        Mobile menu, active-section highlight, scroll reveal, count-up figures,
    │                      card hover light, copy-email button, footer year
    ├── images/
    │   ├── portrait.webp          680×850 profile photo (About section), WebP
    │   ├── portrait-400.webp      400×500 smaller WebP for narrow screens
    │   ├── portrait.jpg           JPEG fallback for browsers without WebP
    │   ├── avatar.webp            240×240 profile photo crop (hero and Contact), WebP
    │   ├── avatar.jpg             JPEG fallback
    │   ├── favicon.svg            "MA" monogram favicon
    │   ├── apple-touch-icon.png   180×180 home-screen icon
    │   ├── og-image.png           1200×630 social sharing preview
    │   ├── architecture.png       3072×2048 architecture diagram (opened from the project card)
    │   ├── architecture-800.webp  Card preview, WebP (also architecture-1200.webp)
    │   ├── architecture-800.jpg   Card preview, JPEG fallback
    │   └── certifications/        Issuer logos. cisco.svg, fortinet.svg, isc2.svg from Simple Icons
    │                              (viewBox trimmed to the mark); aws.svg supplied by the owner, wordmark
    │                              set to white (AWS's reversed version for dark backgrounds).
    │                              SkillFront uses a text label.
    └── fonts/            Reserved for self-hosted fonts (system fonts are used today)
```

## Run locally

Asset paths are root-relative (`/assets/...`), so serve the folder rather than opening the file directly:

```powershell
cd aws-portfolio-platform/website
python -m http.server 8080 --bind 127.0.0.1
```

Open <http://127.0.0.1:8080/>. Edits appear on browser refresh.

## Test checklist

1. The page loads with no errors in the browser DevTools console.
2. The Network tab (cache disabled) shows no 4xx responses.
3. Layout works at 320, 375, 768, 1024 and 1440 px, with no horizontal scrolling.
4. The mobile menu opens and closes (including with the Esc key), and the section links scroll to the right place.
5. Lighthouse scores well on Accessibility, Best Practices and SEO.
6. `http://127.0.0.1:8080/anything` shows the 404 page.

## Production

The canonical address is **https://amintech.online/**. It is used in the canonical link, Open Graph and
Twitter tags, JSON-LD, `robots.txt` and `sitemap.xml`.

### CloudFront settings

| Setting | Value |
|---|---|
| Origin | S3 REST endpoint with Origin Access Control (not the S3 website endpoint) |
| Alternate domain names | `amintech.online` and `www.amintech.online`, with an ACM certificate in `us-east-1` covering both |
| `www` handling | Redirect `www.amintech.online` to `https://amintech.online/` (301), so search engines see one address |
| Default root object | `index.html` |
| Custom error responses | `403` and `404` → `/404.html`, response code `404` (a private bucket answers missing files with `403`) |
| Viewer protocol policy | Redirect HTTP to HTTPS |
| Compression | On (gzip and Brotli) |
| Response headers | Add `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin` and `frame-ancestors 'none'` (this last one cannot be set from a meta tag) |

### Upload

Run from this folder. Assets are cached for a day, pages for five minutes:

```powershell
aws s3 sync assets s3://<bucket-name>/assets --delete --cache-control "public, max-age=86400"
```

```powershell
aws s3 sync . s3://<bucket-name> --delete --exclude "README.md" --exclude "assets/*" --cache-control "public, max-age=300"
```

```powershell
aws cloudfront create-invalidation --distribution-id <distribution-id> --paths "/*"
```

### Contact section

The owner's personal contact details are intentionally not published. The email is a domain mailbox
(`contact@amintech.online`), not a personal address, and the LinkedIn and GitHub links go to those sites' home pages.

## Dependencies

There are none at runtime. The site uses no third-party scripts, stylesheets, fonts, CDNs or analytics, and every file is served from the same origin.
A Content-Security-Policy meta tag restricts all resources to `'self'`.
