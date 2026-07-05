class SeoConfig {
  const SeoConfig({
    required this.siteName,
    required this.baseUrl,
    this.defaultTitle,
    this.defaultDescription,
    this.defaultImage,
    this.defaultLocale,
  });

  factory SeoConfig.defaults() {
    return const SeoConfig(siteName: '', baseUrl: '');
  }

  static const Object _sentinel = Object();

  final String siteName;
  final String baseUrl;
  final String? defaultTitle;
  final String? defaultDescription;
  final String? defaultImage;
  final String? defaultLocale;

  SeoConfig copyWith({
    String? siteName,
    String? baseUrl,
    Object? defaultTitle = _sentinel,
    Object? defaultDescription = _sentinel,
    Object? defaultImage = _sentinel,
    Object? defaultLocale = _sentinel,
  }) {
    return SeoConfig(
      siteName: siteName ?? this.siteName,
      baseUrl: baseUrl ?? this.baseUrl,
      defaultTitle: identical(defaultTitle, _sentinel)
          ? this.defaultTitle
          : defaultTitle as String?,
      defaultDescription: identical(defaultDescription, _sentinel)
          ? this.defaultDescription
          : defaultDescription as String?,
      defaultImage: identical(defaultImage, _sentinel)
          ? this.defaultImage
          : defaultImage as String?,
      defaultLocale: identical(defaultLocale, _sentinel)
          ? this.defaultLocale
          : defaultLocale as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoConfig &&
            other.siteName == siteName &&
            other.baseUrl == baseUrl &&
            other.defaultTitle == defaultTitle &&
            other.defaultDescription == defaultDescription &&
            other.defaultImage == defaultImage &&
            other.defaultLocale == defaultLocale;
  }

  @override
  int get hashCode {
    return Object.hash(
      siteName,
      baseUrl,
      defaultTitle,
      defaultDescription,
      defaultImage,
      defaultLocale,
    );
  }
}
