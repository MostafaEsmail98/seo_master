part of 'seo_schema.dart';

SeoData _productSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  String? brand,
  String? sku,
  String? currency,
  num? price,
  Object? availability,
  String? availabilityString,
  SeoProductCondition? condition,
  num? ratingValue,
  int? reviewCount,
  List<SeoProductUnitOffer> unitOffers = const <SeoProductUnitOffer>[],
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': 'Product',
    'name': title,
  };

  _addStringValue(jsonLd, 'description', description);
  _addStringValue(jsonLd, 'image', image);
  _addStringValue(jsonLd, 'sku', sku);
  _addStringValue(jsonLd, 'itemCondition', condition?.schemaUrl);

  final availabilityUrl = _availabilitySchemaUrl(
    availability,
    availabilityString,
  );

  if (_hasSchemaValue(brand)) {
    jsonLd['brand'] = <String, dynamic>{
      '@type': 'Brand',
      'name': brand!.trim(),
    };
  }

  if (ratingValue != null && reviewCount != null) {
    jsonLd['aggregateRating'] = <String, dynamic>{
      '@type': 'AggregateRating',
      'ratingValue': ratingValue,
      'reviewCount': reviewCount,
    };
  }

  if (unitOffers.isNotEmpty) {
    jsonLd['offers'] = unitOffers
        .map(
          (unit) => _unitOfferJsonLd(
            unit,
            currency: currency,
            availability: availabilityUrl,
            condition: condition,
            sku: sku,
            url: url,
          ),
        )
        .toList(growable: false);
  } else {
    final offers = <String, dynamic>{'@type': 'Offer'};
    _addStringValue(offers, 'priceCurrency', currency);
    _addStringValue(offers, 'availability', availabilityUrl);
    _addStringValue(offers, 'sku', sku);
    _addStringValue(offers, 'url', url);
    if (price != null) {
      offers['price'] = price;
    }

    if (offers.length > 1) {
      jsonLd['offers'] = offers;
    }
  }

  return SeoData(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    type: SeoPageType.product.value,
    locale: locale,
    jsonLd: _mergeJsonLd(jsonLd, jsonLdOverrides),
    extras: _schemaExtras(robots: robots, keywords: keywords),
  );
}

Map<String, dynamic> _unitOfferJsonLd(
  SeoProductUnitOffer unit, {
  String? currency,
  String? availability,
  SeoProductCondition? condition,
  String? sku,
  String? url,
}) {
  final offer = <String, dynamic>{
    '@type': 'Offer',
    'name': unit.name,
    'price': unit.price,
  };

  _addStringValue(offer, 'priceCurrency', unit.currency ?? currency);
  _addStringValue(
    offer,
    'availability',
    unit.availability?.schemaUrl ?? unit.availabilityString ?? availability,
  );
  _addStringValue(
    offer,
    'itemCondition',
    (unit.condition ?? condition)?.schemaUrl,
  );
  _addStringValue(offer, 'sku', unit.sku ?? sku);
  _addStringValue(offer, 'url', unit.url ?? url);

  return offer;
}
