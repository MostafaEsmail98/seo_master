import type { SeoPayload } from "./seo_types.js";

export type SeoResolver = (path: string) => Promise<SeoPayload | null>;

export async function defaultSeoResolver(path: string): Promise<SeoPayload | null> {
  const normalizedPath = normalizePath(path);

  if (normalizedPath === "/products/handmade-desk-lamp") {
    return {
      title: "Handmade Desk Lamp",
      description: "A crawler-friendly product page for a Flutter Web route.",
      image: "https://example.com/images/handmade-desk-lamp.png",
      url: "https://example.com/products/handmade-desk-lamp",
      type: "product",
      locale: "en_US",
      siteName: "Example Store",
      linkTags: [
        {
          rel: "alternate",
          href: "https://example.com/ar/products/handmade-desk-lamp",
          hreflang: "ar"
        }
      ],
      jsonLd: {
        "@context": "https://schema.org",
        "@type": "Product",
        name: "Handmade Desk Lamp",
        description: "A crawler-friendly product page for a Flutter Web route.",
        image: "https://example.com/images/handmade-desk-lamp.png"
      },
      extras: {
        robots: "index, follow",
        twitterSite: "@example_store",
        twitterCreator: "@example_maker"
      }
    };
  }

  if (normalizedPath === "/articles/flutter-seo") {
    return {
      title: "Flutter SEO",
      description: "How crawler-friendly HTML can support Flutter Web SEO.",
      image: "https://example.com/images/flutter-seo.png",
      url: "https://example.com/articles/flutter-seo",
      type: "article",
      locale: "en_US",
      siteName: "Example Store",
      jsonLd: {
        "@context": "https://schema.org",
        "@type": "Article",
        headline: "Flutter SEO",
        description: "How crawler-friendly HTML can support Flutter Web SEO.",
        image: "https://example.com/images/flutter-seo.png"
      },
      extras: {
        author: "Example Team",
        robots: "index, follow",
        keywords: "Flutter, SEO, prerendering"
      }
    };
  }

  return null;
}

function normalizePath(path: string): string {
  if (!path.startsWith("/")) {
    return `/${path}`;
  }

  return path;
}
