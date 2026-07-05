import '../models/seo_article_type.dart';
import '../models/seo_availability.dart';
import '../models/seo_business_type.dart';
import '../models/seo_category_item.dart';
import '../models/seo_data.dart';
import '../models/seo_home_block.dart';
import '../models/seo_link_tag.dart';
import '../models/seo_list_item.dart';
import '../models/seo_page_type.dart';
import '../models/seo_pagination_mode.dart';
import '../models/seo_product_condition.dart';
import '../models/seo_product_unit_offer.dart';
import '../models/seo_robots.dart';

part 'seo_article_schema.dart';
part 'seo_breadcrumb_schema.dart';
part 'seo_faq_schema.dart';
part 'seo_local_business_schema.dart';
part 'seo_product_list_schema.dart';
part 'seo_product_schema.dart';

class SeoSchemas {
  const SeoSchemas._();

  static SeoData product({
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
    @Deprecated('Pass SeoAvailability to availability instead.')
    String? availabilityString,
    SeoProductCondition? condition,
    num? ratingValue,
    int? reviewCount,
    List<SeoProductUnitOffer> unitOffers = const <SeoProductUnitOffer>[],
    Map<String, dynamic>? jsonLdOverrides,
  }) {
    return _productSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      brand: brand,
      sku: sku,
      currency: currency,
      price: price,
      availability: availability,
      availabilityString: availabilityString,
      condition: condition,
      ratingValue: ratingValue,
      reviewCount: reviewCount,
      unitOffers: unitOffers,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData article({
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
    return _articleSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      author: author,
      publishedAt: publishedAt,
      modifiedAt: modifiedAt,
      articleType: articleType,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData productList({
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
    return _productListSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      items: items,
      startPosition: startPosition,
      page: page,
      totalPages: totalPages,
      nextPageUrl: nextPageUrl,
      previousPageUrl: previousPageUrl,
      paginationMode: paginationMode,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData categoryPage({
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
    return _categoryPageSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      items: items,
      startPosition: startPosition,
      page: page,
      totalPages: totalPages,
      nextPageUrl: nextPageUrl,
      previousPageUrl: previousPageUrl,
      paginationMode: paginationMode,
      categoryName: categoryName,
      categoryUrl: categoryUrl,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData categoryList({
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
    return _categoryListSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      categories: categories,
      startPosition: startPosition,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData homePage({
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
    return _homePageSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      blocks: blocks,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData faq({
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
    return _faqSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      keywords: keywords,
      items: items,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData breadcrumb({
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
    return _breadcrumbSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      items: items,
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static SeoData localBusiness({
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
    return _localBusinessSchema(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      locale: locale,
      robots: robots,
      businessName: businessName,
      telephone: telephone,
      address: address,
      businessType: businessType,
      jsonLdOverrides: jsonLdOverrides,
    );
  }
}

Map<String, dynamic> _schemaExtras({
  required SeoRobots robots,
  List<String> keywords = const <String>[],
  String? author,
}) {
  final extras = <String, dynamic>{'robots': robots.value};
  final joinedKeywords = keywords
      .map((keyword) => keyword.trim())
      .where((keyword) => keyword.isNotEmpty)
      .join(', ');

  if (joinedKeywords.isNotEmpty) {
    extras['keywords'] = joinedKeywords;
  }

  _addStringValue(extras, 'author', author);
  return extras;
}

Map<String, dynamic> _mergeJsonLd(
  Map<String, dynamic> jsonLd,
  Map<String, dynamic>? overrides,
) {
  if (overrides == null) {
    return jsonLd;
  }

  return <String, dynamic>{...jsonLd, ...overrides};
}

void _addStringValue(Map<String, dynamic> map, String key, String? value) {
  if (_hasSchemaValue(value)) {
    map[key] = value!.trim();
  }
}

bool _hasSchemaValue(String? value) {
  return value != null && value.trim().isNotEmpty;
}

String? _availabilitySchemaUrl(Object? availability, String? fallback) {
  if (availability is SeoAvailability) {
    return availability.schemaUrl;
  }

  if (availability is String) {
    return availability;
  }

  return fallback;
}
