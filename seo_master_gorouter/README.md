# seo_master_gorouter

Optional GoRouter integration for `seo_master`.

This package keeps `seo_master` core dependency-free while providing a small helper for GoRouter-based apps.

Repository: https://github.com/mostafaesmail98/seo_master_gorouter

## Installation

```yaml
dependencies:
  seo_master_gorouter:
    git:
      url: https://github.com/mostafaesmail98/seo_master_gorouter.git
      ref: main
```

## Usage

```dart
final router = GoRouter(
  routes: [
    seoGoRoute(
      path: '/products/:slug',
      seo: (context, state) {
        final slug = state.pathParameters['slug']!;
        return SeoSchemas.product(
          title: 'Product $slug',
          path: '/products/$slug',
        );
      },
      builder: (context, state) {
        return ProductPage(slug: state.pathParameters['slug']!);
      },
    ),
  ],
);
```

`seoGoRoute` returns a normal `GoRoute`. Its builder wraps your page with `SeoPage` and uses the `SeoData` returned by your SEO builder.
