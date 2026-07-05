import 'seo_availability.dart';
import 'seo_product_condition.dart';

class SeoProductUnitOffer {
  const SeoProductUnitOffer({
    required this.name,
    required this.price,
    this.currency,
    Object? availability,
    @Deprecated('Pass SeoAvailability to availability instead.')
    String? availabilityString,
    this.condition,
    this.sku,
    this.url,
  }) : availability = availability is SeoAvailability ? availability : null,
       availabilityString = availability is String
           ? availability
           : availabilityString;

  static const Object _sentinel = Object();

  final String name;
  final num price;
  final String? currency;
  final SeoAvailability? availability;
  @Deprecated('Use availability instead.')
  final String? availabilityString;
  final SeoProductCondition? condition;
  final String? sku;
  final String? url;

  SeoProductUnitOffer copyWith({
    String? name,
    num? price,
    Object? currency = _sentinel,
    Object? availability = _sentinel,
    Object? availabilityString = _sentinel,
    Object? condition = _sentinel,
    Object? sku = _sentinel,
    Object? url = _sentinel,
  }) {
    return SeoProductUnitOffer(
      name: name ?? this.name,
      price: price ?? this.price,
      currency: identical(currency, _sentinel)
          ? this.currency
          : currency as String?,
      availability: identical(availability, _sentinel)
          ? this.availability
          : availability,
      availabilityString: identical(availabilityString, _sentinel)
          ? this.availabilityString
          : availabilityString as String?,
      condition: identical(condition, _sentinel)
          ? this.condition
          : condition as SeoProductCondition?,
      sku: identical(sku, _sentinel) ? this.sku : sku as String?,
      url: identical(url, _sentinel) ? this.url : url as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeoProductUnitOffer &&
            other.name == name &&
            other.price == price &&
            other.currency == currency &&
            other.availability == availability &&
            other.availabilityString == availabilityString &&
            other.condition == condition &&
            other.sku == sku &&
            other.url == url;
  }

  @override
  int get hashCode {
    return Object.hash(
      name,
      price,
      currency,
      availability,
      availabilityString,
      condition,
      sku,
      url,
    );
  }
}
