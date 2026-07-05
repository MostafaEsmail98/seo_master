import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../config/seo_scope.dart';
import '../models/seo_data.dart';

class SeoPage extends StatefulWidget {
  const SeoPage({super.key, required this.data, required this.child});

  final SeoData data;
  final Widget child;

  @override
  State<SeoPage> createState() => _SeoPageState();
}

class _SeoPageState extends State<SeoPage> {
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      SeoScope.serviceOf(context).apply(widget.data);
    });
  }

  @override
  void didUpdateWidget(SeoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (kIsWeb && oldWidget.data != widget.data) {
      SeoScope.serviceOf(context).apply(widget.data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
