import 'package:flutter/material.dart';
import 'package:seo_master/seo_master.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SeoScope(
      config: const SeoConfig(
        siteName: 'Example Store',
        baseUrl: 'https://example.com',
        defaultTitle: 'Example Store',
        defaultDescription: 'A small Flutter storefront example.',
        defaultImage: 'https://example.com/images/default-share.png',
        defaultLocale: 'en_US',
      ),
      child: MaterialApp(
        title: 'Example Store',
        home: SeoPage(
          data: SeoData(
            title: 'Handmade Desk Lamp',
            description: 'A warm, compact desk lamp built for focused work.',
            path: 'products/handmade-desk-lamp',
            image: 'https://example.com/images/handmade-desk-lamp.png',
            type: 'product',
            locale: 'en_US',
            metaTags: const <SeoMetaTag>[
              SeoMetaTag(name: 'theme-color', content: '#ffffff'),
            ],
            linkTags: const <SeoLinkTag>[
              SeoLinkTag(
                rel: 'alternate',
                href: 'https://example.com/ar/products/handmade-desk-lamp',
                hreflang: 'ar',
              ),
            ],
            jsonLd: const <String, dynamic>{
              '@context': 'https://schema.org',
              '@type': 'Product',
              'name': 'Handmade Desk Lamp',
              'description':
                  'A warm, compact desk lamp built for focused work.',
              'image': 'https://example.com/images/handmade-desk-lamp.png',
            },
            extras: const <String, dynamic>{
              'author': 'Example Store',
              'robots': 'index, follow',
              'keywords': 'desk lamp, handmade lamp, workspace lighting',
              'twitterSite': '@example_store',
              'twitterCreator': '@example_maker',
            },
          ),
          child: const ProductPage(),
        ),
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Example Store')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.lightbulb_outline, size: 72),
              SizedBox(height: 16),
              Text(
                'Handmade Desk Lamp',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'A simple product page wrapped in SeoPage.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
