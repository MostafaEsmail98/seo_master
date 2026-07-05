import '../config/seo_config.dart';
import '../models/seo_data.dart';
import 'seo_validation_issue.dart';
import 'seo_validation_severity.dart';

class SeoValidator {
  const SeoValidator._();

  static List<SeoValidationIssue> validate(SeoData data, {SeoConfig? config}) {
    final issues = <SeoValidationIssue>[];

    _validateTitle(data, issues);
    _validateDescription(data, issues);
    _validateImage(data, issues);
    _validateUrl(data, config, issues);
    _validateProductOfferCurrency(data, issues);
    _validateAggregateRating(data, issues);
    _validateRobots(data, issues);

    return List<SeoValidationIssue>.unmodifiable(issues);
  }

  static void _validateTitle(SeoData data, List<SeoValidationIssue> issues) {
    final title = data.title?.trim();
    if (title == null || title.isEmpty) {
      issues.add(
        const SeoValidationIssue(
          severity: SeoValidationSeverity.error,
          code: 'title_missing',
          message: 'SEO title is missing.',
        ),
      );
      return;
    }

    if (title.length > 60) {
      issues.add(
        const SeoValidationIssue(
          severity: SeoValidationSeverity.warning,
          code: 'title_too_long',
          message: 'SEO title should be 60 characters or fewer.',
        ),
      );
    }
  }

  static void _validateDescription(
    SeoData data,
    List<SeoValidationIssue> issues,
  ) {
    final description = data.description?.trim();
    if (description == null || description.isEmpty) {
      issues.add(
        const SeoValidationIssue(
          severity: SeoValidationSeverity.warning,
          code: 'description_missing',
          message: 'SEO description is missing.',
        ),
      );
      return;
    }

    if (description.length > 160) {
      issues.add(
        const SeoValidationIssue(
          severity: SeoValidationSeverity.warning,
          code: 'description_too_long',
          message: 'SEO description should be 160 characters or fewer.',
        ),
      );
    }
  }

  static void _validateImage(SeoData data, List<SeoValidationIssue> issues) {
    final image = data.image?.trim();
    if (image == null || image.isEmpty || _isAbsoluteHttpUrl(image)) {
      return;
    }

    issues.add(
      const SeoValidationIssue(
        severity: SeoValidationSeverity.warning,
        code: 'image_not_absolute',
        message: 'SEO image should be an absolute http or https URL.',
      ),
    );
  }

  static void _validateUrl(
    SeoData data,
    SeoConfig? config,
    List<SeoValidationIssue> issues,
  ) {
    if (_hasValue(data.url) ||
        _hasValue(data.path) ||
        _hasValue(config?.baseUrl)) {
      return;
    }

    issues.add(
      const SeoValidationIssue(
        severity: SeoValidationSeverity.warning,
        code: 'url_missing',
        message: 'SEO url or path is missing and no baseUrl is configured.',
      ),
    );
  }

  static void _validateProductOfferCurrency(
    SeoData data,
    List<SeoValidationIssue> issues,
  ) {
    if (!_isSchemaType(data.jsonLd, 'Product')) {
      return;
    }

    final offers = data.jsonLd?['offers'];
    final offerMaps = <Map<dynamic, dynamic>>[
      if (offers is Map<dynamic, dynamic>) offers,
      if (offers is List<dynamic>)
        for (final offer in offers)
          if (offer is Map<dynamic, dynamic>) offer,
    ];

    final hasPriceWithoutCurrency = offerMaps.any((offer) {
      return offer.containsKey('price') && !_hasValue(offer['priceCurrency']);
    });

    if (hasPriceWithoutCurrency) {
      issues.add(
        const SeoValidationIssue(
          severity: SeoValidationSeverity.warning,
          code: 'product_price_missing_currency',
          message: 'Product offer has a price but no currency.',
        ),
      );
    }
  }

  static void _validateAggregateRating(
    SeoData data,
    List<SeoValidationIssue> issues,
  ) {
    final aggregateRating = data.jsonLd?['aggregateRating'];
    if (aggregateRating is! Map<dynamic, dynamic>) {
      return;
    }

    final ratingValue = _asNum(aggregateRating['ratingValue']);
    if (ratingValue == null || (ratingValue >= 1 && ratingValue <= 5)) {
      return;
    }

    issues.add(
      const SeoValidationIssue(
        severity: SeoValidationSeverity.warning,
        code: 'aggregate_rating_out_of_range',
        message: 'Aggregate rating value should be between 1 and 5.',
      ),
    );
  }

  static void _validateRobots(SeoData data, List<SeoValidationIssue> issues) {
    final robots = data.extras['robots'];
    if (robots is! String || !robots.contains('noindex')) {
      return;
    }

    final type = data.jsonLd?['@type'];
    final isProductOrArticle =
        type == 'Product' || (type is String && type.contains('Article'));
    if (!isProductOrArticle) {
      return;
    }

    issues.add(
      const SeoValidationIssue(
        severity: SeoValidationSeverity.warning,
        code: 'noindex_schema_page',
        message: 'Product and article schema pages should usually be indexed.',
      ),
    );
  }

  static bool _isAbsoluteHttpUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static bool _isSchemaType(Map<String, dynamic>? jsonLd, String type) {
    return jsonLd?['@type'] == type;
  }

  static bool _hasValue(Object? value) {
    return value is String && value.trim().isNotEmpty;
  }

  static num? _asNum(Object? value) {
    if (value is num) {
      return value;
    }
    if (value is String) {
      return num.tryParse(value);
    }
    return null;
  }
}
