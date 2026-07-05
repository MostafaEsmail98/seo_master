enum SeoAvailability {
  inStock('https://schema.org/InStock'),
  outOfStock('https://schema.org/OutOfStock'),
  preOrder('https://schema.org/PreOrder'),
  limitedAvailability('https://schema.org/LimitedAvailability'),
  onlineOnly('https://schema.org/OnlineOnly');

  const SeoAvailability(this.schemaUrl);

  final String schemaUrl;
}
