enum SeoProductCondition {
  newCondition('https://schema.org/NewCondition'),
  usedCondition('https://schema.org/UsedCondition'),
  refurbishedCondition('https://schema.org/RefurbishedCondition'),
  damagedCondition('https://schema.org/DamagedCondition');

  const SeoProductCondition(this.schemaUrl);

  final String schemaUrl;
}
