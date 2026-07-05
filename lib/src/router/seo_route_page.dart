import 'package:flutter/widgets.dart';

import '../models/seo_data.dart';
import '../widgets/seo_page.dart';

typedef SeoDataBuilder<T> = SeoData Function(T state);

class SeoRoutePage extends StatelessWidget {
  const SeoRoutePage({super.key, required this.data, required this.child});

  final SeoData data;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SeoPage(data: data, child: child);
  }
}
