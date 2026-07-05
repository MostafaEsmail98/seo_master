part of 'seo_schema.dart';

class SeoFaqItem {
  const SeoFaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

SeoData _faqSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  required List<SeoFaqItem> items,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': 'FAQPage',
    'mainEntity': items
        .map(
          (item) => <String, dynamic>{
            '@type': 'Question',
            'name': item.question,
            'acceptedAnswer': <String, dynamic>{
              '@type': 'Answer',
              'text': item.answer,
            },
          },
        )
        .toList(),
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
    extras: _schemaExtras(robots: robots, keywords: keywords),
  );
}
