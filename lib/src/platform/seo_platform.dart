import '../models/resolved_seo_data.dart';
import 'seo_platform_stub.dart'
    if (dart.library.html) 'seo_platform_web.dart'
    as platform;

abstract class SeoPlatform {
  const SeoPlatform();

  void apply(ResolvedSeoData data);

  void clearManagedTags();
}

SeoPlatform getSeoPlatform() {
  return platform.createSeoPlatform();
}
