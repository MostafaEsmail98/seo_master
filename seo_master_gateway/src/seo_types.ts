export interface SeoMetaTag {
  name?: string;
  property?: string;
  content: string;
}

export interface SeoLinkTag {
  rel: string;
  href: string;
  hreflang?: string;
}

export interface SeoScriptTag {
  type: string;
  content: string;
}

export interface SeoPayload {
  title?: string;
  description?: string;
  image?: string;
  url?: string;
  type?: string;
  locale?: string;
  siteName?: string;
  metaTags?: SeoMetaTag[];
  linkTags?: SeoLinkTag[];
  scripts?: SeoScriptTag[];
  jsonLd?: Record<string, unknown>;
  extras?: Record<string, unknown>;
}
