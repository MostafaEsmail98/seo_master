import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:seo_master/seo_master.dart';

typedef SeoRouteSeoBuilder =
    SeoData Function(BuildContext context, GoRouterState state);

GoRoute seoGoRoute({
  required String path,
  required SeoRouteSeoBuilder seo,
  required Widget Function(BuildContext context, GoRouterState state) builder,
  List<RouteBase> routes = const <RouteBase>[],
}) {
  return GoRoute(
    path: path,
    routes: routes,
    builder: (context, state) {
      return SeoPage(data: seo(context, state), child: builder(context, state));
    },
  );
}
