part of 'seo_schema.dart';

SeoData _articleSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  String? author,
  DateTime? publishedAt,
  DateTime? modifiedAt,
  SeoArticleType articleType = SeoArticleType.article,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': articleType.schemaType,
    'headline': title,
  };

  _addStringValue(jsonLd, 'description', description);
  _addStringValue(jsonLd, 'image', image);

  if (_hasSchemaValue(author)) {
    jsonLd['author'] = <String, dynamic>{
      '@type': 'Person',
      'name': author!.trim(),
    };
  }

  if (publishedAt != null) {
    jsonLd['datePublished'] = publishedAt.toIso8601String();
  }

  if (modifiedAt != null) {
    jsonLd['dateModified'] = modifiedAt.toIso8601String();
  }

  return SeoData(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    type: SeoPageType.article.value,
    locale: locale,
    jsonLd: _mergeJsonLd(jsonLd, jsonLdOverrides),
    extras: _schemaExtras(robots: robots, keywords: keywords, author: author),
  );
}
