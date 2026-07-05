part of 'seo_schema.dart';

SeoData _localBusinessSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  String? businessName,
  String? telephone,
  String? address,
  SeoBusinessType businessType = SeoBusinessType.localBusiness,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': businessType.schemaType,
    'name': _hasSchemaValue(businessName) ? businessName!.trim() : title,
  };

  _addStringValue(jsonLd, 'description', description);
  _addStringValue(jsonLd, 'image', image);
  _addStringValue(jsonLd, 'telephone', telephone);
  _addStringValue(jsonLd, 'address', address);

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
