// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:html' as html;

import '../models/resolved_seo_data.dart';
import '../models/seo_alternate_language.dart';
import '../models/seo_link_tag.dart';
import '../models/seo_meta_tag.dart';
import '../models/seo_script_tag.dart';
import 'seo_platform.dart';

class SeoPlatformWeb implements SeoPlatform {
  const SeoPlatformWeb();

  @override
  void apply(ResolvedSeoData data) {
    if (_hasValue(data.title)) {
      html.document.title = data.title!;
    }

    clearManagedTags();

    _addMeta(name: 'description', content: data.description);

    _addMeta(property: 'og:title', content: data.title);
    _addMeta(property: 'og:description', content: data.description);
    _addMeta(property: 'og:image', content: data.image);
    _addMeta(property: 'og:image:alt', content: data.title);
    _addMeta(
      property: 'og:image:secure_url',
      content: _secureImageUrl(data.image),
    );
    _addMeta(property: 'og:url', content: data.url);
    _addMeta(property: 'og:type', content: data.type);
    _addMeta(property: 'og:site_name', content: data.siteName);
    _addMeta(property: 'og:locale', content: data.locale);

    _addMeta(name: 'twitter:card', content: 'summary_large_image');
    _addMeta(name: 'twitter:title', content: data.title);
    _addMeta(name: 'twitter:description', content: data.description);
    _addMeta(name: 'twitter:image', content: data.image);
    _addMeta(name: 'twitter:url', content: data.url);
    _addMeta(name: 'twitter:site', content: _stringExtra(data, 'twitterSite'));
    _addMeta(
      name: 'twitter:creator',
      content: _stringExtra(data, 'twitterCreator'),
    );

    _addMeta(name: 'robots', content: _stringExtra(data, 'robots'));
    _addMeta(name: 'author', content: _stringExtra(data, 'author'));
    _addMeta(name: 'keywords', content: _stringExtra(data, 'keywords'));

    _addLink(rel: 'canonical', href: data.url);

    for (final tag in data.metaTags) {
      _addCustomMeta(tag);
    }

    for (final tag in data.linkTags) {
      _addCustomLink(tag);
    }

    for (final alternateLanguage in data.alternateLanguages) {
      _addAlternateLanguage(alternateLanguage);
    }

    for (final tag in data.scriptTags) {
      _addCustomScript(tag);
    }

    if (data.jsonLd case final jsonLd? when jsonLd.isNotEmpty) {
      _addScript(type: 'application/ld+json', content: jsonEncode(jsonLd));
    }
  }

  @override
  void clearManagedTags() {
    for (final element in html.document.querySelectorAll(
      '[data-managed-by="seo_master"]',
    )) {
      element.remove();
    }
  }
}

SeoPlatform createSeoPlatform() {
  return const SeoPlatformWeb();
}

void _addCustomMeta(SeoMetaTag tag) {
  _addMeta(name: tag.name, property: tag.property, content: tag.content);
}

void _addCustomLink(SeoLinkTag tag) {
  _addLink(rel: tag.rel, href: tag.href, hreflang: tag.hreflang);
}

void _addAlternateLanguage(SeoAlternateLanguage alternateLanguage) {
  _addLink(
    rel: 'alternate',
    href: alternateLanguage.url,
    hreflang: alternateLanguage.locale,
  );
}

void _addCustomScript(SeoScriptTag tag) {
  _addScript(type: tag.type, content: tag.content);
}

void _addMeta({String? name, String? property, String? content}) {
  if (!_hasValue(content) || (!_hasValue(name) && !_hasValue(property))) {
    return;
  }

  final element = html.MetaElement()
    ..content = content!.trim()
    ..setAttribute('data-managed-by', 'seo_master');

  if (_hasValue(name)) {
    element.name = name!.trim();
  }

  if (_hasValue(property)) {
    element.setAttribute('property', property!.trim());
  }

  _appendToHead(element);
}

void _addLink({String? rel, String? href, String? hreflang}) {
  if (!_hasValue(rel) || !_hasValue(href)) {
    return;
  }

  final element = html.LinkElement()
    ..rel = rel!.trim()
    ..href = href!.trim()
    ..setAttribute('data-managed-by', 'seo_master');

  if (_hasValue(hreflang)) {
    element.hreflang = hreflang!.trim();
  }

  _appendToHead(element);
}

void _addScript({String? type, String? content}) {
  if (!_hasValue(type) || !_hasValue(content) || !_isAllowedScriptType(type)) {
    return;
  }

  final element = html.ScriptElement()
    ..type = type!.trim()
    ..text = content!.trim()
    ..setAttribute('data-managed-by', 'seo_master');

  _appendToHead(element);
}

void _appendToHead(html.Element element) {
  html.document.head?.append(element);
}

bool _hasValue(String? value) {
  return value != null && value.trim().isNotEmpty;
}

bool _isAllowedScriptType(String? type) {
  final normalizedType = type?.trim().toLowerCase();
  return normalizedType == 'application/ld+json' ||
      normalizedType == 'application/json';
}

String? _secureImageUrl(String? image) {
  if (!_hasValue(image)) {
    return null;
  }

  final trimmedImage = image!.trim();
  return trimmedImage.startsWith('https://') ? trimmedImage : null;
}

String? _stringExtra(ResolvedSeoData data, String key) {
  final value = data.extras[key];
  if (value is! String || !_hasValue(value)) {
    return null;
  }

  return value;
}
