part of 'seo_schema.dart';

class SeoBreadcrumbItem {
  const SeoBreadcrumbItem({required this.name, required this.item});

  final String name;
  final String item;
}

SeoData _breadcrumbSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  required List<SeoBreadcrumbItem> items,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': 'BreadcrumbList',
    'itemListElement': <Map<String, dynamic>>[
      for (var index = 0; index < items.length; index += 1)
        <String, dynamic>{
          '@type': 'ListItem',
          'position': index + 1,
          'name': items[index].name,
          'item': items[index].item,
        },
    ],
  };

  return SeoData(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    type: SeoPageType.website.value,
    locale: locale,
    jsonLd: _mergeJsonLd(jsonLd, jsonLdOverrides),
    extras: _schemaExtras(robots: robots),
  );
}
