enum SeoChangeFrequency {
  always('always'),
  hourly('hourly'),
  daily('daily'),
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly'),
  never('never');

  const SeoChangeFrequency(this.value);

  final String value;
}
