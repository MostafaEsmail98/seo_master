import 'package:flutter/widgets.dart';

import '../service/seo_service.dart';
import 'seo_config.dart';

class SeoScope extends StatefulWidget {
  const SeoScope({
    super.key,
    required this.config,
    SeoService? service,
    required this.child,
  }) : _providedService = service;

  final SeoConfig config;
  final Widget child;
  final SeoService? _providedService;

  static SeoScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SeoScopeInherited>()
        ?.scope;
  }

  static SeoScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope != null) {
      return scope;
    }

    throw FlutterError(
      'SeoScope.of() called with a context that does not contain a SeoScope.',
    );
  }

  static SeoConfig configOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_SeoScopeInherited>()
            ?.config ??
        SeoConfig.defaults();
  }

  static SeoService serviceOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_SeoScopeInherited>()
            ?.service ??
        SeoService();
  }

  @override
  State<SeoScope> createState() => _SeoScopeState();
}

class _SeoScopeState extends State<SeoScope> {
  late SeoService _service;

  @override
  void initState() {
    super.initState();
    _service = widget._providedService ?? SeoService(config: widget.config);
  }

  @override
  void didUpdateWidget(SeoScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._providedService != oldWidget._providedService) {
      _service = widget._providedService ?? SeoService(config: widget.config);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SeoScopeInherited(
      scope: widget,
      config: widget.config,
      service: _service,
      child: widget.child,
    );
  }
}

class _SeoScopeInherited extends InheritedWidget {
  const _SeoScopeInherited({
    required this.scope,
    required this.config,
    required this.service,
    required super.child,
  });

  final SeoScope scope;
  final SeoConfig config;
  final SeoService service;

  @override
  bool updateShouldNotify(_SeoScopeInherited oldWidget) {
    return config != oldWidget.config || service != oldWidget.service;
  }
}
