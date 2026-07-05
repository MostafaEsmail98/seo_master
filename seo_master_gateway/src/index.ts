import express from "express";
import { existsSync } from "node:fs";
import path from "node:path";
import { isSeoBot } from "./bot_detector.js";
import { renderNotFoundHtml, renderSeoHtml } from "./html_renderer.js";
import { defaultSeoResolver } from "./seo_resolver.js";
import type { SeoPayload } from "./seo_types.js";

const app = express();
const port = Number(process.env.PORT ?? 3000);
const flutterWebDir = path.resolve(process.env.FLUTTER_WEB_DIR ?? "../build/web");
const flutterIndexPath = path.join(flutterWebDir, "index.html");

app.get("/health", (_request, response) => {
  response.type("text/plain").send("ok");
});

app.get("/render", (request, response) => {
  const payload = samplePayload(request.protocol, request.get("host") ?? "localhost");
  response.type("html").send(renderSeoHtml(payload));
});

app.use(express.static(flutterWebDir, { index: false }));

app.get("*", async (request, response) => {
  const userAgent = request.get("user-agent") ?? "";
  const requestedPath = request.path;

  if (isSeoBot(userAgent)) {
    const payload = await defaultSeoResolver(requestedPath);

    if (payload != null) {
      response.type("html").send(renderSeoHtml(payload));
      return;
    }

    response.status(404).type("html").send(renderNotFoundHtml(requestedPath));
    return;
  }

  if (!existsSync(flutterIndexPath)) {
    response
      .status(500)
      .type("text/plain")
      .send("Flutter Web index.html not found. Set FLUTTER_WEB_DIR.");
    return;
  }

  response.sendFile(flutterIndexPath);
});

app.listen(port, () => {
  console.log(`seo_master_gateway listening on port ${port}`);
  console.log(`serving Flutter Web build from ${flutterWebDir}`);
});

function samplePayload(protocol: string, host: string): SeoPayload {
  const url = `${protocol}://${host}/products/handmade-desk-lamp`;

  return {
    title: "Handmade Desk Lamp",
    description: "A crawler-friendly HTML example for a Flutter Web route.",
    image: `${protocol}://${host}/images/handmade-desk-lamp.png`,
    url,
    type: "product",
    locale: "en_US",
    siteName: "Example Store",
    linkTags: [
      {
        rel: "alternate",
        href: `${protocol}://${host}/ar/products/handmade-desk-lamp`,
        hreflang: "ar"
      }
    ],
    jsonLd: {
      "@context": "https://schema.org",
      "@type": "Product",
      name: "Handmade Desk Lamp",
      description: "A crawler-friendly HTML example for a Flutter Web route.",
      image: `${protocol}://${host}/images/handmade-desk-lamp.png`
    },
    extras: {
      robots: "index, follow",
      twitterSite: "@example_store",
      twitterCreator: "@example_maker"
    }
  };
}
