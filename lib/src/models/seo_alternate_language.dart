class SeoAlternateLanguage {
  const SeoAlternateLanguage({required this.locale, required this.url});

  final String locale;
  final String url;

  SeoAlternateLanguage copyWith({String? locale, String? url}) {
    return SeoAlternateLanguage(
      locale: locale ?? this.locale,
      url: url ?? this.url,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoAlternateLanguage &&
            other.locale == locale &&
            other.url == url;
  }

  @override
  int get hashCode => Object.hash(locale, url);
}
