class SeoMetaTag {
  const SeoMetaTag({this.name, this.property, required this.content})
    : assert(name != null || property != null);

  static const Object _sentinel = Object();

  final String? name;
  final String? property;
  final String content;

  SeoMetaTag copyWith({
    Object? name = _sentinel,
    Object? property = _sentinel,
    String? content,
  }) {
    return SeoMetaTag(
      name: identical(name, _sentinel) ? this.name : name as String?,
      property: identical(property, _sentinel)
          ? this.property
          : property as String?,
      content: content ?? this.content,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoMetaTag &&
            other.name == name &&
            other.property == property &&
            other.content == content;
  }

  @override
  int get hashCode => Object.hash(name, property, content);
}
