enum SeoRobots {
  indexFollow('index, follow'),
  noIndexFollow('noindex, follow'),
  indexNoFollow('index, nofollow'),
  noIndexNoFollow('noindex, nofollow');

  const SeoRobots(this.value);

  final String value;
}
