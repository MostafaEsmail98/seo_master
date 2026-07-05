class SeoLinkTag {
  const SeoLinkTag({required this.rel, required this.href, this.hreflang});

  static const Object _sentinel = Object();

  final String rel;
  final String href;
  final String? hreflang;

  SeoLinkTag copyWith({
    String? rel,
    String? href,
    Object? hreflang = _sentinel,
  }) {
    return SeoLinkTag(
      rel: rel ?? this.rel,
      href: href ?? this.href,
      hreflang: identical(hreflang, _sentinel)
          ? this.hreflang
          : hreflang as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoLinkTag &&
            other.rel == rel &&
            other.href == href &&
            other.hreflang == hreflang;
  }

  @override
  int get hashCode => Object.hash(rel, href, hreflang);
}
