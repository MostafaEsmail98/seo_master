import 'seo_alternate_language.dart';
import 'seo_link_tag.dart';
import 'seo_meta_tag.dart';
import 'seo_page_type.dart';
import 'seo_robots.dart';
import 'seo_script_tag.dart';
import '../schemas/seo_schema.dart';
import '../utils/deep_collection.dart';

class SeoData {
  SeoData({
    this.title,
    this.description,
    this.image,
    this.path,
    this.url,
    this.type,
    this.locale,
    this.siteName,
    List<SeoMetaTag> metaTags = const <SeoMetaTag>[],
    List<SeoLinkTag> linkTags = const <SeoLinkTag>[],
    List<SeoScriptTag> scriptTags = const <SeoScriptTag>[],
    List<SeoAlternateLanguage> alternateLanguages =
        const <SeoAlternateLanguage>[],
    Map<String, dynamic>? jsonLd,
    Map<String, dynamic> extras = const <String, dynamic>{},
  }) : metaTags = immutableList(metaTags),
       linkTags = immutableList(linkTags),
       scriptTags = immutableList(scriptTags),
       alternateLanguages = immutableList(alternateLanguages),
       jsonLd = jsonLd == null ? null : immutableMap(jsonLd),
       extras = immutableMap(extras);

  factory SeoData.basic({
    String? title,
    String? description,
    String? path,
    String? url,
    String? image,
    SeoPageType type = SeoPageType.website,
    String? locale,
    SeoRobots robots = SeoRobots.indexFollow,
    List<String> keywords = const <String>[],
    String? author,
    String? twitterSite,
    String? twitterCreator,
    Map<String, dynamic>? jsonLdOverrides,
  }) {
    return SeoData(
      title: title,
      description: description,
      path: path,
      url: url,
      image: image,
      type: type.value,
      locale: locale,
      jsonLd: jsonLdOverrides == null
          ? null
          : <String, dynamic>{...jsonLdOverrides},
      extras: _buildExtras(
        robots: robots,
        keywords: keywords,
        author: author,
        twitterSite: twitterSite,
        twitterCreator: twitterCreator,
      ),
    );
  }

  @Deprecated('Use SeoSchemas.product() instead.')
  factory SeoData.product({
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
    String? availability,
    Map<String, dynamic>? jsonLdOverrides,
  }) {
    return SeoSchemas.product(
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
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  @Deprecated('Use SeoSchemas.article() instead.')
  factory SeoData.article({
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
    Map<String, dynamic>? jsonLdOverrides,
  }) {
    return SeoSchemas.article(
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
      jsonLdOverrides: jsonLdOverrides,
    );
  }

  static const Object _sentinel = Object();

  final String? title;
  final String? description;
  final String? image;
  final String? path;
  final String? url;
  final String? type;
  final String? locale;
  final String? siteName;
  final List<SeoMetaTag> metaTags;
  final List<SeoLinkTag> linkTags;
  final List<SeoScriptTag> scriptTags;
  final List<SeoAlternateLanguage> alternateLanguages;
  final Map<String, dynamic>? jsonLd;
  final Map<String, dynamic> extras;

  SeoData copyWith({
    Object? title = _sentinel,
    Object? description = _sentinel,
    Object? image = _sentinel,
    Object? path = _sentinel,
    Object? url = _sentinel,
    Object? type = _sentinel,
    Object? locale = _sentinel,
    Object? siteName = _sentinel,
    List<SeoMetaTag>? metaTags,
    List<SeoLinkTag>? linkTags,
    List<SeoScriptTag>? scriptTags,
    List<SeoAlternateLanguage>? alternateLanguages,
    Object? jsonLd = _sentinel,
    Map<String, dynamic>? extras,
  }) {
    return SeoData(
      title: identical(title, _sentinel) ? this.title : title as String?,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      image: identical(image, _sentinel) ? this.image : image as String?,
      path: identical(path, _sentinel) ? this.path : path as String?,
      url: identical(url, _sentinel) ? this.url : url as String?,
      type: identical(type, _sentinel) ? this.type : type as String?,
      locale: identical(locale, _sentinel) ? this.locale : locale as String?,
      siteName: identical(siteName, _sentinel)
          ? this.siteName
          : siteName as String?,
      metaTags: metaTags ?? this.metaTags,
      linkTags: linkTags ?? this.linkTags,
      scriptTags: scriptTags ?? this.scriptTags,
      alternateLanguages: alternateLanguages ?? this.alternateLanguages,
      jsonLd: identical(jsonLd, _sentinel)
          ? this.jsonLd
          : jsonLd as Map<String, dynamic>?,
      extras: extras ?? this.extras,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoData &&
            other.title == title &&
            other.description == description &&
            other.image == image &&
            other.path == path &&
            other.url == url &&
            other.type == type &&
            other.locale == locale &&
            other.siteName == siteName &&
            deepEquals(other.metaTags, metaTags) &&
            deepEquals(other.linkTags, linkTags) &&
            deepEquals(other.scriptTags, scriptTags) &&
            deepEquals(other.alternateLanguages, alternateLanguages) &&
            deepEquals(other.jsonLd, jsonLd) &&
            deepEquals(other.extras, extras);
  }

  @override
  int get hashCode {
    return Object.hash(
      title,
      description,
      image,
      path,
      url,
      type,
      locale,
      siteName,
      deepHash(metaTags),
      deepHash(linkTags),
      deepHash(scriptTags),
      deepHash(alternateLanguages),
      deepHash(jsonLd),
      deepHash(extras),
    );
  }
}

Map<String, dynamic> _buildExtras({
  required SeoRobots robots,
  List<String> keywords = const <String>[],
  String? author,
  String? twitterSite,
  String? twitterCreator,
}) {
  final extras = <String, dynamic>{'robots': robots.value};
  final joinedKeywords = keywords
      .map((keyword) => keyword.trim())
      .where((keyword) => keyword.isNotEmpty)
      .join(', ');

  if (joinedKeywords.isNotEmpty) {
    extras['keywords'] = joinedKeywords;
  }

  _addStringExtra(extras, 'author', author);
  _addStringExtra(extras, 'twitterSite', twitterSite);
  _addStringExtra(extras, 'twitterCreator', twitterCreator);

  return extras;
}

void _addStringExtra(Map<String, dynamic> map, String key, String? value) {
  if (_hasValue(value)) {
    map[key] = value!.trim();
  }
}

bool _hasValue(String? value) {
  return value != null && value.trim().isNotEmpty;
}
