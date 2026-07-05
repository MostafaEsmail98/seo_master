class SeoListItem {
  const SeoListItem({
    required this.name,
    required this.url,
    this.image,
    this.description,
  });

  static const Object _sentinel = Object();

  final String name;
  final String url;
  final String? image;
  final String? description;

  SeoListItem copyWith({
    String? name,
    String? url,
    Object? image = _sentinel,
    Object? description = _sentinel,
  }) {
    return SeoListItem(
      name: name ?? this.name,
      url: url ?? this.url,
      image: identical(image, _sentinel) ? this.image : image as String?,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoListItem &&
            other.name == name &&
            other.url == url &&
            other.image == image &&
            other.description == description;
  }

  @override
  int get hashCode => Object.hash(name, url, image, description);
}
