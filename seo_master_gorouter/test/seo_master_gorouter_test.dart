import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:seo_master/seo_master.dart';
import 'package:seo_master_gorouter/seo_master_gorouter.dart';

void main() {
  testWidgets('seoGoRoute builds child wrapped by SeoPage', (tester) async {
    final router = GoRouter(
      initialLocation: '/products/lamp',
      routes: <RouteBase>[
        seoGoRoute(
          path: '/products/:slug',
          seo: (context, state) {
            return SeoSchemas.product(
              title: 'Product ${state.pathParameters['slug']}',
              path: '/products/${state.pathParameters['slug']}',
            );
          },
          builder: (context, state) {
            return Text(
              'Product ${state.pathParameters['slug']}',
              textDirection: TextDirection.ltr,
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      WidgetsApp.router(color: const Color(0xffffffff), routerConfig: router),
    );

    expect(find.byType(SeoPage), findsOneWidget);
    expect(find.text('Product lamp'), findsOneWidget);
  });
}
