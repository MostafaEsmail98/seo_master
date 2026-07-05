import '../config/seo_config.dart';
import '../models/seo_data.dart';
import '../platform/seo_platform.dart';
import '../resolver/seo_resolver.dart';

class SeoService {
  SeoService({SeoConfig? config, SeoPlatform? platform})
    : _config = config ?? SeoConfig.defaults(),
      _platform = platform ?? getSeoPlatform();

  final SeoConfig _config;
  final SeoPlatform _platform;

  void apply(SeoData data) {
    final resolvedData = SeoResolver.resolve(data, _config);
    _platform.apply(resolvedData);
  }

  void resetToDefault() {
    apply(SeoData());
  }

  void clearManagedTags() {
    _platform.clearManagedTags();
  }
}
