# seo_master_gateway

`seo_master_gateway` is a small Node.js + TypeScript gateway for serving crawler-friendly HTML for Flutter Web routes.

Flutter Web apps can update metadata at runtime, but many social crawlers and link preview bots read the first HTML response before JavaScript runs. This gateway gives you a generic place to detect SEO bots and return HTML with title, meta, Open Graph, Twitter, canonical, and JSON-LD tags.

## How It Connects To Flutter Web

A typical production setup can route normal users to your Flutter Web app and route crawler requests through this gateway. The gateway can render SEO HTML from the same kind of payload your Flutter app uses with `seo_master`.

This starter project does not include a database. `defaultSeoResolver` currently uses hardcoded examples, but you can replace it with any payload source you prefer, such as static files, an API, or generated Dart/JSON output.

## Request Flow

```text
SEO bot -> gateway resolves route SEO payload -> returns crawler-friendly HTML
User    -> gateway returns Flutter Web index.html
Assets  -> gateway serves Flutter Web static files
```

Static assets such as `/main.dart.js`, `/flutter_bootstrap.js`, and `/assets/*` are served from `FLUTTER_WEB_DIR`.

## Build Flutter Web

From your Flutter project root:

```sh
flutter build web
```

By default, the gateway looks for the Flutter Web build at:

```text
../build/web
```

You can override it with `FLUTTER_WEB_DIR`.

## Scripts

```sh
npm install
FLUTTER_WEB_DIR=../build/web npm run dev
npm run build
npm start
```

`PORT` defaults to `3000`.

```sh
PORT=8080 FLUTTER_WEB_DIR=/var/www/flutter_app npm start
```

If `index.html` is missing, normal user fallback requests return:

```text
Flutter Web index.html not found. Set FLUTTER_WEB_DIR.
```

## Routes

- `GET /health` returns `ok`.
- `GET /render` returns sample crawler-friendly HTML.
- `GET /products/handmade-desk-lamp` returns SEO HTML for bots and `index.html` for users.
- `GET /articles/flutter-seo` returns SEO HTML for bots and `index.html` for users.
- `GET *` returns 404 SEO HTML for bots when no payload exists, or `index.html` for users.

## Deployment Flow

1. Build your Flutter Web app with `flutter build web`.
2. Deploy the Flutter build output somewhere accessible to the gateway.
3. Set `FLUTTER_WEB_DIR` to that build directory.
4. Replace `defaultSeoResolver` with your real route-to-SEO-payload source.
5. Send crawler and user traffic to the gateway.

## Bot Detection

The gateway detects common crawlers including Googlebot, Bingbot, Facebook, Twitter, LinkedIn, WhatsApp, Telegram, Discord, and Slack.
