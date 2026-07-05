class SeoRobotsGenerator {
  const SeoRobotsGenerator._();

  static String generate({
    List<String> allow = const <String>['/'],
    List<String> disallow = const <String>[],
    String? sitemapUrl,
    String userAgent = '*',
  }) {
    final buffer = StringBuffer()..writeln('User-agent: ${userAgent.trim()}');

    for (final path in allow) {
      if (_hasValue(path)) {
        buffer.writeln('Allow: ${path.trim()}');
      }
    }

    for (final path in disallow) {
      if (_hasValue(path)) {
        buffer.writeln('Disallow: ${path.trim()}');
      }
    }

    if (_hasValue(sitemapUrl)) {
      buffer.writeln('Sitemap: ${sitemapUrl!.trim()}');
    }

    return buffer.toString();
  }
}

bool _hasValue(String? value) {
  return value != null && value.trim().isNotEmpty;
}
