import '../models/seo_change_frequency.dart';

class SeoSitemapUrl {
  const SeoSitemapUrl({
    required this.loc,
    this.lastModified,
    this.changeFrequencyType,
    @Deprecated('Use changeFrequencyType instead.') this.changeFrequency,
    this.priority,
  });

  final String loc;
  final DateTime? lastModified;
  final SeoChangeFrequency? changeFrequencyType;
  @Deprecated('Use changeFrequencyType instead.')
  final String? changeFrequency;
  final double? priority;
}

class SeoSitemapGenerator {
  const SeoSitemapGenerator._();

  static String generate(List<SeoSitemapUrl> urls) {
    final buffer = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');

    for (final url in urls) {
      buffer.writeln('  <url>');
      buffer.writeln('    <loc>${_escapeXml(url.loc)}</loc>');

      if (url.lastModified != null) {
        buffer.writeln(
          '    <lastmod>${_formatDate(url.lastModified!)}</lastmod>',
        );
      }

      final changeFrequency =
          url.changeFrequencyType?.value ?? url.changeFrequency;

      if (_hasValue(changeFrequency)) {
        buffer.writeln(
          '    <changefreq>${_escapeXml(changeFrequency!.trim())}</changefreq>',
        );
      }

      if (url.priority != null) {
        buffer.writeln('    <priority>${url.priority}</priority>');
      }

      buffer.writeln('  </url>');
    }

    buffer.writeln('</urlset>');
    return buffer.toString();
  }
}

String _formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String _escapeXml(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

bool _hasValue(String? value) {
  return value != null && value.trim().isNotEmpty;
}
