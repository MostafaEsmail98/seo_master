enum SeoBusinessType {
  localBusiness('LocalBusiness'),
  store('Store'),
  restaurant('Restaurant'),
  cafe('CafeOrCoffeeShop'),
  pharmacy('Pharmacy'),
  hotel('Hotel'),
  gym('SportsActivityLocation');

  const SeoBusinessType(this.schemaType);

  final String schemaType;
}
