/// A non-executable SEO script tag.
///
/// This is intended for structured data and other non-executable SEO payloads,
/// such as `application/ld+json` or `application/json`.
///
/// Executable JavaScript injection is intentionally not supported by the web
/// implementation.
class SeoScriptTag {
  const SeoScriptTag({required this.type, required this.content});

  final String type;
  final String content;

  SeoScriptTag copyWith({String? type, String? content}) {
    return SeoScriptTag(
      type: type ?? this.type,
      content: content ?? this.content,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoScriptTag && other.type == type && other.content == content;
  }

  @override
  int get hashCode => Object.hash(type, content);
}
