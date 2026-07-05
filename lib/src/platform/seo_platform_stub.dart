import '../models/resolved_seo_data.dart';
import 'seo_platform.dart';

class SeoPlatformStub implements SeoPlatform {
  const SeoPlatformStub();

  @override
  void apply(ResolvedSeoData data) {}

  @override
  void clearManagedTags() {}
}

SeoPlatform createSeoPlatform() {
  return const SeoPlatformStub();
}
