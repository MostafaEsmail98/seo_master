class SeoHomeItem {
  const SeoHomeItem({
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

  SeoHomeItem copyWith({
    String? name,
    String? url,
    Object? image = _sentinel,
    Object? description = _sentinel,
  }) {
    return SeoHomeItem(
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
        other is SeoHomeItem &&
            other.name == name &&
            other.url == url &&
            other.image == image &&
            other.description == description;
  }

  @override
  int get hashCode => Object.hash(name, url, image, description);
}

enum SeoHomeBlockType { section, division, category, productList, custom }

class SeoHomeBlock {
  SeoHomeBlock._({
    required this.name,
    required this.type,
    required List<SeoHomeItem> items,
    this.description,
  }) : items = List<SeoHomeItem>.unmodifiable(items);

  factory SeoHomeBlock.sections({
    required String name,
    required List<SeoHomeItem> sections,
    String? description,
  }) {
    return SeoHomeBlock._(
      name: name,
      type: SeoHomeBlockType.section,
      items: sections,
      description: description,
    );
  }

  factory SeoHomeBlock.divisions({
    required String name,
    required List<SeoHomeItem> divisions,
    String? description,
  }) {
    return SeoHomeBlock._(
      name: name,
      type: SeoHomeBlockType.division,
      items: divisions,
      description: description,
    );
  }

  factory SeoHomeBlock.categories({
    required String name,
    required List<SeoHomeItem> categories,
    String? description,
  }) {
    return SeoHomeBlock._(
      name: name,
      type: SeoHomeBlockType.category,
      items: categories,
      description: description,
    );
  }

  factory SeoHomeBlock.products({
    required String name,
    required List<SeoHomeItem> products,
    String? description,
  }) {
    return SeoHomeBlock._(
      name: name,
      type: SeoHomeBlockType.productList,
      items: products,
      description: description,
    );
  }

  factory SeoHomeBlock.custom({
    required String name,
    required List<SeoHomeItem> items,
    String? description,
  }) {
    return SeoHomeBlock._(
      name: name,
      type: SeoHomeBlockType.custom,
      items: items,
      description: description,
    );
  }

  final String name;
  final SeoHomeBlockType type;
  final List<SeoHomeItem> items;
  final String? description;

  SeoHomeBlock copyWith({
    String? name,
    SeoHomeBlockType? type,
    List<SeoHomeItem>? items,
    Object? description = _sentinel,
  }) {
    return SeoHomeBlock._(
      name: name ?? this.name,
      type: type ?? this.type,
      items: items ?? this.items,
      description: identical(description, _sentinel)
          ? this.description
          : description as String?,
    );
  }

  static const Object _sentinel = Object();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoHomeBlock &&
            other.name == name &&
            other.type == type &&
            _listEquals(other.items, items) &&
            other.description == description;
  }

  @override
  int get hashCode {
    return Object.hash(name, type, Object.hashAll(items), description);
  }
}

bool _listEquals<T>(List<T> first, List<T> second) {
  if (first.length != second.length) {
    return false;
  }

  for (var index = 0; index < first.length; index += 1) {
    if (first[index] != second[index]) {
      return false;
    }
  }

  return true;
}
