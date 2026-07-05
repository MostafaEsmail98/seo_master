import '../config/seo_config.dart';
import '../models/resolved_seo_data.dart';
import '../models/seo_data.dart';

class SeoResolver {
  const SeoResolver._();

  static ResolvedSeoData resolve(SeoData data, SeoConfig config) {
    return ResolvedSeoData(
      title: data.title ?? config.defaultTitle,
      description: data.description ?? config.defaultDescription,
      image: data.image ?? config.defaultImage,
      url: data.url ?? _resolveUrl(config.baseUrl, data.path),
      type: data.type,
      locale: data.locale ?? config.defaultLocale,
      siteName: data.siteName ?? config.siteName,
      metaTags: data.metaTags,
      linkTags: data.linkTags,
      scriptTags: data.scriptTags,
      alternateLanguages: data.alternateLanguages,
      jsonLd: data.jsonLd,
      extras: data.extras,
    );
  }

  static String _resolveUrl(String baseUrl, String? path) {
    if (path == null || path.isEmpty) {
      return baseUrl;
    }

    final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final normalizedPath = path.replaceFirst(RegExp(r'^/+'), '');

    if (normalizedBaseUrl.isEmpty) {
      return normalizedPath;
    }

    if (normalizedPath.isEmpty) {
      return normalizedBaseUrl;
    }

    return '$normalizedBaseUrl/$normalizedPath';
  }
}
