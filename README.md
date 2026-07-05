# seo_master

Generic Flutter SEO package for Web with safe no-op behavior on Android and iOS.

`seo_master` lets Flutter apps describe page-level SEO with immutable Dart models and simple widgets. On Flutter Web, it updates `document.title` and managed meta/link/script tags at runtime. On mobile, it is a safe no-op, so the same app code can be shared across platforms.

## What It Helps With

`seo_master` is useful for Google/runtime SEO in Flutter Web apps, especially when pages are navigated client-side and metadata needs to follow the active screen.

Runtime metadata updates can help browsers and crawlers that execute JavaScript. Social preview crawlers may require metadata in the initial HTML response, so rich link previews can still need a backend, prerendering, or SSR-style HTML later.

## Installation

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  seo_master:
    git:
      url: https://github.com/mostafaesmail98/seo_master.git
      ref: main
```

Then run:

```sh
flutter pub get
```

## Basic Setup

Wrap your app with `SeoScope` and provide a global `SeoConfig`.

```dart
import 'package:flutter/material.dart';
import 'package:seo_master/seo_master.dart';

void main() {
  runApp(
    SeoScope(
      config: const SeoConfig(
        siteName: 'Example Store',
        baseUrl: 'https://example.com',
        defaultTitle: 'Example Store',
        defaultDescription: 'A small Flutter storefront example.',
        defaultImage: 'https://example.com/images/default-share.png',
        defaultLocale: 'en_US',
      ),
      child: const MyApp(),
    ),
  );
}
```

## Page Usage

Use `SeoPage` around the page or screen that should apply SEO data when it becomes active.

```dart
class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SeoPage(
      data: SeoSchemas.product(
        title: 'Handmade Desk Lamp',
        description: 'A warm, compact desk lamp built for focused work.',
        path: 'products/handmade-desk-lamp',
        image: 'https://example.com/images/handmade-desk-lamp.png',
        currency: 'USD',
        price: 49.99,
        availability: 'https://schema.org/InStock',
      ),
      child: const ProductView(),
    );
  }
}
```

If `url` is not provided, `seo_master` resolves it from `baseUrl + path`.

## Schema Helpers

Use `SeoSchemas` for common structured data.

```dart
final articleSeo = SeoSchemas.article(
  title: 'Flutter SEO Basics',
  description: 'How runtime metadata can support Flutter Web SEO.',
  path: 'articles/flutter-seo-basics',
  image: 'https://example.com/images/flutter-seo.png',
  author: 'Example Team',
  publishedAt: DateTime.utc(2026, 6, 23),
  keywords: const ['Flutter', 'SEO', 'Web'],
);
```

Available helpers:

- `SeoSchemas.product`
- `SeoSchemas.article`
- `SeoSchemas.faq`
- `SeoSchemas.breadcrumb`
- `SeoSchemas.localBusiness`

You can override or extend generated JSON-LD with `jsonLdOverrides`.

```dart
final seo = SeoSchemas.product(
  title: 'Lamp',
  price: 100,
  currency: 'EGP',
  jsonLdOverrides: <String, dynamic>{
    'brand': {'@type': 'Brand', 'name': 'My Brand'},
    'aggregateRating': {'@type': 'AggregateRating', 'ratingValue': 4.8},
  },
);
```

## Generic Metadata

For custom pages, use `SeoData.basic` or the generic `SeoData` constructor.

```dart
final seo = SeoData.basic(
  title: 'About Example Store',
  description: 'Learn more about Example Store.',
  path: 'about',
  keywords: const ['store', 'about'],
  author: 'Example Team',
);
```

Custom tags are also supported:

```dart
final seo = SeoData(
  title: 'Custom Page',
  path: 'custom',
  metaTags: const <SeoMetaTag>[
    SeoMetaTag(name: 'theme-color', content: '#ffffff'),
  ],
  linkTags: const <SeoLinkTag>[
    SeoLinkTag(
      rel: 'alternate',
      href: 'https://example.com/ar/custom',
      hreflang: 'ar',
    ),
  ],
  jsonLd: const <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': 'WebPage',
    'name': 'Custom Page',
  },
);
```

## Alternate Languages

Add hreflang alternates with `SeoAlternateLanguage`.

```dart
final seo = SeoData(
  title: 'Product',
  path: 'products/lamp',
  alternateLanguages: const <SeoAlternateLanguage>[
    SeoAlternateLanguage(locale: 'en', url: 'https://example.com/products/lamp'),
    SeoAlternateLanguage(locale: 'ar', url: 'https://example.com/ar/products/lamp'),
  ],
);
```

## Sitemap And Robots

Generate sitemap.xml content from Dart:

```dart
final sitemap = SeoSitemapGenerator.generate(
  <SeoSitemapUrl>[
    SeoSitemapUrl(
      loc: 'https://example.com/',
      lastModified: DateTime.utc(2026, 6, 23),
      changeFrequency: 'daily',
      priority: 1.0,
    ),
  ],
);
```

Generate robots.txt content:

```dart
final robots = SeoRobotsGenerator.generate(
  allow: const ['/'],
  disallow: const ['/admin'],
  sitemapUrl: 'https://example.com/sitemap.xml',
);
```

## Route-Based Apps

`seo_master` does not depend on a router. For lightweight route builders, `SeoRoutePage` wraps `SeoPage`.

```dart
return SeoRoutePage(
  data: SeoSchemas.product(
    title: 'Product $slug',
    path: '/products/$slug',
  ),
  child: ProductPage(slug: slug),
);
```

For GoRouter-specific helpers, use the optional companion package `seo_master_gorouter`.

## Platform Behavior

On Flutter Web, `seo_master` updates:

- `document.title`
- managed meta tags
- managed link tags
- managed JSON-LD and non-executable SEO scripts

Managed tags are marked with `data-managed-by="seo_master"` and replaced on each apply. Tags not managed by `seo_master` are left untouched.

On Android and iOS, `seo_master` is a safe no-op.
