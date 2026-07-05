part of 'seo_schema.dart';

SeoData _productListSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  required List<SeoListItem> items,
  int startPosition = 1,
  int? page,
  int? totalPages,
  String? nextPageUrl,
  String? previousPageUrl,
  SeoPaginationMode paginationMode = SeoPaginationMode.paged,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  return _collectionPageSchema(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    locale: locale,
    robots: robots,
    keywords: keywords,
    items: items.map(_collectionItemFromListItem).toList(growable: false),
    startPosition: startPosition,
    page: page,
    totalPages: totalPages,
    nextPageUrl: nextPageUrl,
    previousPageUrl: previousPageUrl,
    paginationMode: paginationMode,
    jsonLdOverrides: jsonLdOverrides,
  );
}

SeoData _categoryPageSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  required List<SeoListItem> items,
  int startPosition = 1,
  int? page,
  int? totalPages,
  String? nextPageUrl,
  String? previousPageUrl,
  SeoPaginationMode paginationMode = SeoPaginationMode.paged,
  String? categoryName,
  String? categoryUrl,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final about = _categoryAboutJsonLd(
    categoryName: categoryName,
    categoryUrl: categoryUrl,
  );

  return _collectionPageSchema(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    locale: locale,
    robots: robots,
    keywords: keywords,
    items: items.map(_collectionItemFromListItem).toList(growable: false),
    startPosition: startPosition,
    page: page,
    totalPages: totalPages,
    nextPageUrl: nextPageUrl,
    previousPageUrl: previousPageUrl,
    paginationMode: paginationMode,
    additionalJsonLd: about == null
        ? const <String, dynamic>{}
        : <String, dynamic>{'about': about},
    jsonLdOverrides: jsonLdOverrides,
  );
}

SeoData _categoryListSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  required List<SeoCategoryItem> categories,
  int startPosition = 1,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  return _collectionPageSchema(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    locale: locale,
    robots: robots,
    keywords: keywords,
    items: categories
        .map(_collectionItemFromCategoryItem)
        .toList(growable: false),
    startPosition: startPosition,
    jsonLdOverrides: jsonLdOverrides,
  );
}

SeoData _homePageSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  required List<SeoHomeBlock> blocks,
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': 'WebPage',
    'name': title,
    'hasPart': blocks.map(_homeBlockJsonLd).toList(growable: false),
  };

  _addStringValue(jsonLd, 'description', description);
  _addStringValue(jsonLd, 'image', image);
  _addStringValue(jsonLd, 'url', url);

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

SeoData _collectionPageSchema({
  required String title,
  String? description,
  String? path,
  String? url,
  String? image,
  String? locale,
  SeoRobots robots = SeoRobots.indexFollow,
  List<String> keywords = const <String>[],
  required List<_CollectionListItem> items,
  int startPosition = 1,
  int? page,
  int? totalPages,
  String? nextPageUrl,
  String? previousPageUrl,
  SeoPaginationMode paginationMode = SeoPaginationMode.paged,
  Map<String, dynamic> additionalJsonLd = const <String, dynamic>{},
  Map<String, dynamic>? jsonLdOverrides,
}) {
  final jsonLd = _collectionPageJsonLd(
    title: title,
    description: description,
    url: url,
    image: image,
    items: items,
    startPosition: startPosition,
    additionalJsonLd: additionalJsonLd,
  );

  return SeoData(
    title: title,
    description: description,
    path: path,
    url: url,
    image: image,
    type: SeoPageType.product.value,
    locale: locale,
    linkTags: _paginationLinkTags(
      nextPageUrl: nextPageUrl,
      previousPageUrl: previousPageUrl,
    ),
    jsonLd: _mergeJsonLd(jsonLd, jsonLdOverrides),
    extras: _paginationExtras(
      robots: robots,
      keywords: keywords,
      page: page,
      totalPages: totalPages,
      paginationMode: paginationMode,
    ),
  );
}

Map<String, dynamic> _homeBlockJsonLd(SeoHomeBlock block) {
  return _collectionPageJsonLd(
    title: block.name,
    description: block.description,
    items: block.items.map(_collectionItemFromHomeItem).toList(growable: false),
    additionalJsonLd: <String, dynamic>{'additionalType': block.type.name},
  );
}

Map<String, dynamic> _collectionPageJsonLd({
  required String title,
  String? description,
  String? url,
  String? image,
  required List<_CollectionListItem> items,
  int startPosition = 1,
  Map<String, dynamic> additionalJsonLd = const <String, dynamic>{},
}) {
  final jsonLd = <String, dynamic>{
    '@context': 'https://schema.org',
    '@type': 'CollectionPage',
    'name': title,
    'mainEntity': <String, dynamic>{
      '@type': 'ItemList',
      'itemListElement': items
          .asMap()
          .entries
          .map(
            (entry) => _collectionListItemJsonLd(
              entry.value,
              position: startPosition + entry.key,
            ),
          )
          .toList(growable: false),
    },
  };

  _addStringValue(jsonLd, 'description', description);
  _addStringValue(jsonLd, 'image', image);
  _addStringValue(jsonLd, 'url', url);
  jsonLd.addAll(additionalJsonLd);

  return jsonLd;
}

List<SeoLinkTag> _paginationLinkTags({
  String? nextPageUrl,
  String? previousPageUrl,
}) {
  return <SeoLinkTag>[
    if (_hasSchemaValue(nextPageUrl))
      SeoLinkTag(rel: 'next', href: nextPageUrl!.trim()),
    if (_hasSchemaValue(previousPageUrl))
      SeoLinkTag(rel: 'prev', href: previousPageUrl!.trim()),
  ];
}

Map<String, dynamic> _paginationExtras({
  required SeoRobots robots,
  List<String> keywords = const <String>[],
  int? page,
  int? totalPages,
  SeoPaginationMode paginationMode = SeoPaginationMode.paged,
}) {
  final extras = _schemaExtras(robots: robots, keywords: keywords);
  extras['paginationMode'] = paginationMode.value;
  if (page != null) {
    extras['page'] = page;
  }
  if (totalPages != null) {
    extras['totalPages'] = totalPages;
  }

  return extras;
}

Map<String, dynamic>? _categoryAboutJsonLd({
  String? categoryName,
  String? categoryUrl,
}) {
  if (!_hasSchemaValue(categoryName) && !_hasSchemaValue(categoryUrl)) {
    return null;
  }

  final about = <String, dynamic>{'@type': 'Thing'};
  _addStringValue(about, 'name', categoryName);
  _addStringValue(about, 'url', categoryUrl);
  return about;
}

Map<String, dynamic> _collectionListItemJsonLd(
  _CollectionListItem item, {
  required int position,
}) {
  final listItem = <String, dynamic>{
    '@type': 'ListItem',
    'position': position,
    'url': item.url,
    'name': item.name,
  };

  _addStringValue(listItem, 'image', item.image);
  _addStringValue(listItem, 'description', item.description);

  return listItem;
}

_CollectionListItem _collectionItemFromListItem(SeoListItem item) {
  return _CollectionListItem(
    name: item.name,
    url: item.url,
    image: item.image,
    description: item.description,
  );
}

_CollectionListItem _collectionItemFromCategoryItem(SeoCategoryItem item) {
  return _CollectionListItem(
    name: item.name,
    url: item.url,
    image: item.image,
    description: item.description,
  );
}

_CollectionListItem _collectionItemFromHomeItem(SeoHomeItem item) {
  return _CollectionListItem(
    name: item.name,
    url: item.url,
    image: item.image,
    description: item.description,
  );
}

class _CollectionListItem {
  const _CollectionListItem({
    required this.name,
    required this.url,
    this.image,
    this.description,
  });

  final String name;
  final String url;
  final String? image;
  final String? description;
}
