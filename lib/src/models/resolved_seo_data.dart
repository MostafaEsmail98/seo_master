import 'seo_alternate_language.dart';
import 'seo_link_tag.dart';
import 'seo_meta_tag.dart';
import 'seo_script_tag.dart';
import '../utils/deep_collection.dart';

class ResolvedSeoData {
  ResolvedSeoData({
    this.title,
    this.description,
    this.image,
    required this.url,
    this.type,
    this.locale,
    required this.siteName,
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

  static const Object _sentinel = Object();

  final String? title;
  final String? description;
  final String? image;
  final String url;
  final String? type;
  final String? locale;
  final String siteName;
  final List<SeoMetaTag> metaTags;
  final List<SeoLinkTag> linkTags;
  final List<SeoScriptTag> scriptTags;
  final List<SeoAlternateLanguage> alternateLanguages;
  final Map<String, dynamic>? jsonLd;
  final Map<String, dynamic> extras;

  ResolvedSeoData copyWith({
    Object? title = _sentinel,
    Object? description = _sentinel,
    Object? image = _sentinel,
    String? url,
    Object? type = _sentinel,
    Object? locale = _sentinel,
    String? siteName,
    List<SeoMetaTag>? metaTags,
    List<SeoLinkTag>? linkTags,
    List<SeoScriptTag>? scriptTags,
    List<SeoAlternateLanguage>? alternateLanguages,
    Object? jsonLd = _sentinel,
    Map<String, dynamic>? extras,
  }) {
    return ResolvedSeoData(
      title: identical(title, _sentinel) ? this.title : title as String?,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
      image: identical(image, _sentinel) ? this.image : image as String?,
      url: url ?? this.url,
      type: identical(type, _sentinel) ? this.type : type as String?,
      locale: identical(locale, _sentinel) ? this.locale : locale as String?,
      siteName: siteName ?? this.siteName,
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
        other is ResolvedSeoData &&
            other.title == title &&
            other.description == description &&
            other.image == image &&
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
