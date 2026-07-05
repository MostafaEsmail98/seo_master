import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:seo_master/seo_master.dart';
import 'package:seo_master/src/models/resolved_seo_data.dart';
import 'package:seo_master/src/platform/seo_platform.dart';
import 'package:seo_master/src/resolver/seo_resolver.dart';

void main() {
  test('exports placeholder types', () {
    expect(SeoConfig.defaults(), isA<SeoConfig>());
    expect(SeoData(), isA<SeoData>());
    expect(SeoService(), isA<SeoService>());
  });

  test('resolves config defaults and normalizes path URLs', () {
    final resolved = SeoResolver.resolve(
      SeoData(
        path: 'products/1',
        alternateLanguages: <SeoAlternateLanguage>[
          SeoAlternateLanguage(
            locale: 'ar',
            url: 'https://site.com/ar/products/1',
          ),
          SeoAlternateLanguage(
            locale: 'en-US',
            url: 'https://site.com/en-us/products/1',
          ),
        ],
      ),
      const SeoConfig(
        siteName: 'Site',
        baseUrl: 'https://site.com/',
        defaultTitle: 'Default title',
        defaultDescription: 'Default description',
        defaultImage: 'https://site.com/image.png',
        defaultLocale: 'en_US',
      ),
    );

    expect(resolved.title, 'Default title');
    expect(resolved.description, 'Default description');
    expect(resolved.image, 'https://site.com/image.png');
    expect(resolved.url, 'https://site.com/products/1');
    expect(resolved.locale, 'en_US');
    expect(resolved.siteName, 'Site');
    expect(resolved.alternateLanguages, const <SeoAlternateLanguage>[
      SeoAlternateLanguage(locale: 'ar', url: 'https://site.com/ar/products/1'),
      SeoAlternateLanguage(
        locale: 'en-US',
        url: 'https://site.com/en-us/products/1',
      ),
    ]);
  });

  test('SeoAlternateLanguage supports immutable value behavior', () {
    const alternateLanguage = SeoAlternateLanguage(
      locale: 'en',
      url: 'https://site.com/en',
    );

    expect(
      alternateLanguage,
      const SeoAlternateLanguage(locale: 'en', url: 'https://site.com/en'),
    );
    expect(
      alternateLanguage.copyWith(locale: 'fr'),
      const SeoAlternateLanguage(locale: 'fr', url: 'https://site.com/en'),
    );
  });

  test('SeoData deep map equality has matching order-insensitive hashCode', () {
    final first = SeoData(
      jsonLd: <String, dynamic>{
        'name': 'Lamp',
        'details': <String, dynamic>{'price': 100, 'currency': 'EGP'},
      },
    );
    final second = SeoData(
      jsonLd: <String, dynamic>{
        'details': <String, dynamic>{'currency': 'EGP', 'price': 100},
        'name': 'Lamp',
      },
    );

    expect(first, second);
    expect(first.hashCode, second.hashCode);
  });

  test('SeoData defensively copies mutable collection inputs', () {
    final metaTags = <SeoMetaTag>[
      const SeoMetaTag(name: 'description', content: 'Initial'),
    ];
    final jsonLd = <String, dynamic>{
      'name': 'Lamp',
      'nested': <String, dynamic>{'value': 'Initial'},
    };
    final extras = <String, dynamic>{'robots': 'index, follow'};

    final data = SeoData(metaTags: metaTags, jsonLd: jsonLd, extras: extras);

    metaTags.add(const SeoMetaTag(name: 'author', content: 'Changed'));
    jsonLd['name'] = 'Changed';
    (jsonLd['nested'] as Map<String, dynamic>)['value'] = 'Changed';
    extras['robots'] = 'noindex, nofollow';

    expect(data.metaTags, hasLength(1));
    expect(data.jsonLd?['name'], 'Lamp');
    expect(
      (data.jsonLd?['nested'] as Map<String, dynamic>)['value'],
      'Initial',
    );
    expect(data.extras['robots'], 'index, follow');
    expect(
      () => data.metaTags.add(const SeoMetaTag(name: 'x', content: 'y')),
      throwsUnsupportedError,
    );
  });

  test('ResolvedSeoData defensively copies mutable collection inputs', () {
    final metaTags = <SeoMetaTag>[
      const SeoMetaTag(name: 'description', content: 'Initial'),
    ];
    final jsonLd = <String, dynamic>{'name': 'Lamp'};
    final extras = <String, dynamic>{'robots': 'index, follow'};

    final data = ResolvedSeoData(
      url: 'https://site.com',
      siteName: 'Site',
      metaTags: metaTags,
      jsonLd: jsonLd,
      extras: extras,
    );

    metaTags.clear();
    jsonLd['name'] = 'Changed';
    extras['robots'] = 'noindex, nofollow';

    expect(data.metaTags, hasLength(1));
    expect(data.jsonLd?['name'], 'Lamp');
    expect(data.extras['robots'], 'index, follow');
  });

  test('SeoSitemapGenerator includes loc and date fields', () {
    final sitemap = SeoSitemapGenerator.generate(<SeoSitemapUrl>[
      SeoSitemapUrl(
        loc: 'https://site.com/products/1',
        lastModified: DateTime.utc(2026, 6, 23),
        // ignore: deprecated_member_use_from_same_package
        changeFrequency: 'weekly',
        priority: 0.8,
      ),
    ]);

    expect(sitemap, contains('<loc>https://site.com/products/1</loc>'));
    expect(sitemap, contains('<lastmod>2026-06-23</lastmod>'));
    expect(sitemap, contains('<changefreq>weekly</changefreq>'));
    expect(sitemap, contains('<priority>0.8</priority>'));
  });

  test('SeoSitemapGenerator escapes XML values', () {
    final sitemap = SeoSitemapGenerator.generate(const <SeoSitemapUrl>[
      SeoSitemapUrl(loc: 'https://site.com/search?q=a&name=<lamp>'),
    ]);

    expect(
      sitemap,
      contains('<loc>https://site.com/search?q=a&amp;name=&lt;lamp&gt;</loc>'),
    );
  });

  test('SeoRobotsGenerator includes user-agent directives', () {
    final robots = SeoRobotsGenerator.generate(
      allow: const <String>['/'],
      disallow: const <String>['/admin'],
    );

    expect(robots, contains('User-agent: *'));
    expect(robots, contains('Allow: /'));
    expect(robots, contains('Disallow: /admin'));
  });

  test('SeoRobotsGenerator includes sitemap when provided', () {
    final robots = SeoRobotsGenerator.generate(
      sitemapUrl: 'https://site.com/sitemap.xml',
    );

    expect(robots, contains('Sitemap: https://site.com/sitemap.xml'));
  });

  test('SeoSitemapGenerator changeFrequencyType daily outputs daily', () {
    final sitemap = SeoSitemapGenerator.generate(const <SeoSitemapUrl>[
      SeoSitemapUrl(
        loc: 'https://site.com/products/1',
        changeFrequencyType: SeoChangeFrequency.daily,
      ),
    ]);

    expect(sitemap, contains('<changefreq>daily</changefreq>'));
  });

  test('platform factory returns a no-op implementation', () {
    final platform = getSeoPlatform();
    final data = ResolvedSeoData(url: 'https://site.com', siteName: 'Site');

    expect(platform, isA<SeoPlatform>());
    expect(() => platform.apply(data), returnsNormally);
    expect(platform.clearManagedTags, returnsNormally);
  });

  test('SeoScriptTag can be created for non-executable SEO scripts', () {
    const scriptTag = SeoScriptTag(
      type: 'application/ld+json',
      content: '{"@context":"https://schema.org"}',
    );

    expect(scriptTag.type, 'application/ld+json');
    expect(scriptTag.content, '{"@context":"https://schema.org"}');
  });

  test('SeoPageType and SeoRobots expose SEO string values', () {
    expect(SeoPageType.website.value, 'website');
    expect(SeoPageType.product.value, 'product');
    expect(SeoPageType.article.value, 'article');
    expect(SeoPageType.profile.value, 'profile');

    expect(SeoRobots.indexFollow.value, 'index, follow');
    expect(SeoRobots.noIndexFollow.value, 'noindex, follow');
    expect(SeoRobots.indexNoFollow.value, 'index, nofollow');
    expect(SeoRobots.noIndexNoFollow.value, 'noindex, nofollow');
  });

  test('SeoData.basic maps typed helpers into generic SeoData', () {
    final data = SeoData.basic(
      title: 'Basic page',
      path: 'basic',
      type: SeoPageType.profile,
      robots: SeoRobots.noIndexNoFollow,
      keywords: const <String>['one', 'two'],
      author: 'Author',
      twitterSite: '@site',
      twitterCreator: '@creator',
    );

    expect(data.title, 'Basic page');
    expect(data.path, 'basic');
    expect(data.type, 'profile');
    expect(data.extras['robots'], 'noindex, nofollow');
    expect(data.extras['keywords'], 'one, two');
    expect(data.extras['author'], 'Author');
    expect(data.extras['twitterSite'], '@site');
    expect(data.extras['twitterCreator'], '@creator');
  });

  test('SeoSchemas.product creates Product JSON-LD', () {
    final data = SeoSchemas.product(
      title: 'Lamp',
      description: 'Desk lamp',
      image: 'https://site.com/lamp.png',
      keywords: const <String>['lamp', 'lighting'],
      brand: 'Bright Co',
      sku: 'LAMP-1',
      currency: 'USD',
      price: 49.99,
      availability: 'https://schema.org/InStock',
    );

    expect(data.type, 'product');
    expect(data.extras['robots'], 'index, follow');
    expect(data.extras['keywords'], 'lamp, lighting');
    expect(data.jsonLd?['@type'], 'Product');
    expect(data.jsonLd?['name'], 'Lamp');
    expect(data.jsonLd?['description'], 'Desk lamp');
    expect(data.jsonLd?['image'], 'https://site.com/lamp.png');
    expect(data.jsonLd?['sku'], 'LAMP-1');
    expect(data.jsonLd?['brand'], <String, dynamic>{
      '@type': 'Brand',
      'name': 'Bright Co',
    });
    expect(data.jsonLd?['offers'], <String, dynamic>{
      '@type': 'Offer',
      'priceCurrency': 'USD',
      'availability': 'https://schema.org/InStock',
      'sku': 'LAMP-1',
      'price': 49.99,
    });
  });

  test('SeoSchemas.product applies JSON-LD overrides', () {
    final data = SeoSchemas.product(
      title: 'Lamp',
      brand: 'Generated Brand',
      jsonLdOverrides: <String, dynamic>{
        'brand': <String, dynamic>{'@type': 'Brand', 'name': 'Override Brand'},
        'aggregateRating': <String, dynamic>{
          '@type': 'AggregateRating',
          'ratingValue': 4.8,
        },
        'description': null,
      },
    );

    expect(data.jsonLd?['brand'], <String, dynamic>{
      '@type': 'Brand',
      'name': 'Override Brand',
    });
    expect(data.jsonLd?['aggregateRating'], <String, dynamic>{
      '@type': 'AggregateRating',
      'ratingValue': 4.8,
    });
    expect(data.jsonLd?['description'], isNull);
  });

  test('SeoSchemas.product availability outputs schema.org/InStock', () {
    final data = SeoSchemas.product(
      title: 'Lamp',
      price: 49.99,
      availability: SeoAvailability.inStock,
    );

    expect(
      (data.jsonLd?['offers'] as Map<String, dynamic>)['availability'],
      'https://schema.org/InStock',
    );
  });

  test('SeoSchemas.product condition outputs schema.org/NewCondition', () {
    final data = SeoSchemas.product(
      title: 'Lamp',
      condition: SeoProductCondition.newCondition,
    );

    expect(data.jsonLd?['itemCondition'], 'https://schema.org/NewCondition');
  });

  test('SeoSchemas.product with unitOffers generates offers as List', () {
    final data = SeoSchemas.product(
      title: 'Coffee',
      url: 'https://site.com/coffee',
      sku: 'COFFEE',
      currency: 'USD',
      availability: 'https://schema.org/InStock',
      condition: SeoProductCondition.newCondition,
      unitOffers: const <SeoProductUnitOffer>[
        SeoProductUnitOffer(name: '250g bag', price: 12.5, sku: 'COFFEE-250'),
        SeoProductUnitOffer(
          name: '1kg bag',
          price: 42,
          currency: 'EUR',
          availability: 'https://schema.org/PreOrder',
          condition: SeoProductCondition.refurbishedCondition,
          url: 'https://site.com/coffee-1kg',
        ),
      ],
    );

    expect(data.jsonLd?['offers'], <Map<String, dynamic>>[
      <String, dynamic>{
        '@type': 'Offer',
        'name': '250g bag',
        'price': 12.5,
        'priceCurrency': 'USD',
        'availability': 'https://schema.org/InStock',
        'itemCondition': 'https://schema.org/NewCondition',
        'sku': 'COFFEE-250',
        'url': 'https://site.com/coffee',
      },
      <String, dynamic>{
        '@type': 'Offer',
        'name': '1kg bag',
        'price': 42,
        'priceCurrency': 'EUR',
        'availability': 'https://schema.org/PreOrder',
        'itemCondition': 'https://schema.org/RefurbishedCondition',
        'sku': 'COFFEE',
        'url': 'https://site.com/coffee-1kg',
      },
    ]);
  });

  test('SeoSchemas.product unit currency fallback works', () {
    final data = SeoSchemas.product(
      title: 'Tea',
      currency: 'EGP',
      unitOffers: const <SeoProductUnitOffer>[
        SeoProductUnitOffer(name: 'Cup', price: 30),
      ],
    );

    final offers = data.jsonLd?['offers'] as List<dynamic>;
    expect((offers.single as Map<String, dynamic>)['priceCurrency'], 'EGP');
  });

  test('SeoSchemas.product unit offer availability outputs OutOfStock', () {
    final data = SeoSchemas.product(
      title: 'Tea',
      unitOffers: const <SeoProductUnitOffer>[
        SeoProductUnitOffer(
          name: 'Tin',
          price: 20,
          availability: SeoAvailability.outOfStock,
        ),
      ],
    );

    final offers = data.jsonLd?['offers'] as List<dynamic>;
    expect(
      (offers.single as Map<String, dynamic>)['availability'],
      'https://schema.org/OutOfStock',
    );
  });

  test(
    'SeoSchemas.product unit availability overrides product availability',
    () {
      final data = SeoSchemas.product(
        title: 'Tea',
        availability: SeoAvailability.inStock,
        unitOffers: const <SeoProductUnitOffer>[
          SeoProductUnitOffer(
            name: 'Tin',
            price: 20,
            availability: SeoAvailability.outOfStock,
          ),
        ],
      );

      final offers = data.jsonLd?['offers'] as List<dynamic>;
      expect(
        (offers.single as Map<String, dynamic>)['availability'],
        'https://schema.org/OutOfStock',
      );
    },
  );

  test('SeoSchemas.product unit condition overrides product condition', () {
    final data = SeoSchemas.product(
      title: 'Tea',
      condition: SeoProductCondition.newCondition,
      unitOffers: const <SeoProductUnitOffer>[
        SeoProductUnitOffer(
          name: 'Tin',
          price: 20,
          condition: SeoProductCondition.usedCondition,
        ),
      ],
    );

    final offers = data.jsonLd?['offers'] as List<dynamic>;
    expect(
      (offers.single as Map<String, dynamic>)['itemCondition'],
      'https://schema.org/UsedCondition',
    );
  });

  test(
    'SeoSchemas.product product-level availability fallback works for units',
    () {
      final data = SeoSchemas.product(
        title: 'Tea',
        availability: SeoAvailability.inStock,
        unitOffers: const <SeoProductUnitOffer>[
          SeoProductUnitOffer(name: 'Tin', price: 20),
        ],
      );

      final offers = data.jsonLd?['offers'] as List<dynamic>;
      expect(
        (offers.single as Map<String, dynamic>)['availability'],
        'https://schema.org/InStock',
      );
    },
  );

  test('SeoSchemas.product existing single price behavior still works', () {
    final data = SeoSchemas.product(
      title: 'Lamp',
      sku: 'LAMP-1',
      url: 'https://site.com/lamp',
      currency: 'USD',
      price: 49.99,
      availability: 'https://schema.org/InStock',
    );

    expect(data.jsonLd?['offers'], <String, dynamic>{
      '@type': 'Offer',
      'priceCurrency': 'USD',
      'availability': 'https://schema.org/InStock',
      'sku': 'LAMP-1',
      'url': 'https://site.com/lamp',
      'price': 49.99,
    });
  });

  test('SeoSchemas.product jsonLdOverrides can still override offers', () {
    final data = SeoSchemas.product(
      title: 'Coffee',
      currency: 'USD',
      unitOffers: const <SeoProductUnitOffer>[
        SeoProductUnitOffer(name: '250g bag', price: 12.5),
      ],
      jsonLdOverrides: <String, dynamic>{
        'offers': <String, dynamic>{
          '@type': 'AggregateOffer',
          'lowPrice': 12.5,
          'highPrice': 42,
          'priceCurrency': 'USD',
        },
      },
    );

    expect(data.jsonLd?['offers'], <String, dynamic>{
      '@type': 'AggregateOffer',
      'lowPrice': 12.5,
      'highPrice': 42,
      'priceCurrency': 'USD',
    });
  });

  test(
    'SeoSchemas.product with ratingValue and reviewCount generates AggregateRating',
    () {
      final data = SeoSchemas.product(
        title: 'Lamp',
        ratingValue: 4.8,
        reviewCount: 120,
      );

      expect(data.jsonLd?['aggregateRating'], <String, dynamic>{
        '@type': 'AggregateRating',
        'ratingValue': 4.8,
        'reviewCount': 120,
      });
    },
  );

  test(
    'SeoSchemas.product with ratingValue only does not generate AggregateRating',
    () {
      final data = SeoSchemas.product(title: 'Lamp', ratingValue: 4.8);

      expect(data.jsonLd?.containsKey('aggregateRating'), isFalse);
    },
  );

  test('SeoSchemas.product jsonLdOverrides can override aggregateRating', () {
    final data = SeoSchemas.product(
      title: 'Lamp',
      ratingValue: 4.8,
      reviewCount: 120,
      jsonLdOverrides: <String, dynamic>{
        'aggregateRating': <String, dynamic>{
          '@type': 'AggregateRating',
          'ratingValue': 5,
          'reviewCount': 10,
        },
      },
    );

    expect(data.jsonLd?['aggregateRating'], <String, dynamic>{
      '@type': 'AggregateRating',
      'ratingValue': 5,
      'reviewCount': 10,
    });
  });

  test('SeoSchemas.productList generates CollectionPage', () {
    final data = SeoSchemas.productList(
      title: 'Products',
      description: 'Product listing',
      items: const <SeoListItem>[
        SeoListItem(name: 'Lamp', url: 'https://site.com/lamp'),
      ],
    );

    expect(data.jsonLd?['@type'], 'CollectionPage');
    expect(data.jsonLd?['name'], 'Products');
    expect(data.jsonLd?['description'], 'Product listing');
  });

  test('SeoSchemas.productList generates ItemList', () {
    final data = SeoSchemas.productList(
      title: 'Products',
      items: const <SeoListItem>[
        SeoListItem(
          name: 'Lamp',
          url: 'https://site.com/lamp',
          image: 'https://site.com/lamp.png',
          description: 'Desk lamp',
        ),
      ],
    );

    expect(data.jsonLd?['mainEntity'], <String, dynamic>{
      '@type': 'ItemList',
      'itemListElement': <Map<String, dynamic>>[
        <String, dynamic>{
          '@type': 'ListItem',
          'position': 1,
          'url': 'https://site.com/lamp',
          'name': 'Lamp',
          'image': 'https://site.com/lamp.png',
          'description': 'Desk lamp',
        },
      ],
    });
  });

  test('SeoSchemas.productList item positions are correct', () {
    final data = SeoSchemas.productList(
      title: 'Products',
      startPosition: 21,
      items: const <SeoListItem>[
        SeoListItem(name: 'Lamp', url: 'https://site.com/lamp'),
        SeoListItem(name: 'Chair', url: 'https://site.com/chair'),
      ],
    );

    final mainEntity = data.jsonLd?['mainEntity'] as Map<String, dynamic>;
    final items = mainEntity['itemListElement'] as List<dynamic>;

    expect((items.first as Map<String, dynamic>)['position'], 21);
    expect((items.last as Map<String, dynamic>)['position'], 22);
  });

  test('SeoSchemas.productList next and prev links are added', () {
    final data = SeoSchemas.productList(
      title: 'Products',
      nextPageUrl: 'https://site.com/products?page=3',
      previousPageUrl: 'https://site.com/products?page=1',
      items: const <SeoListItem>[
        SeoListItem(name: 'Lamp', url: 'https://site.com/lamp'),
      ],
    );

    expect(data.linkTags, const <SeoLinkTag>[
      SeoLinkTag(rel: 'next', href: 'https://site.com/products?page=3'),
      SeoLinkTag(rel: 'prev', href: 'https://site.com/products?page=1'),
    ]);
  });

  test('SeoSchemas.productList paginationMode is stored in extras', () {
    final data = SeoSchemas.productList(
      title: 'Products',
      page: 2,
      totalPages: 5,
      items: const <SeoListItem>[
        SeoListItem(name: 'Lamp', url: 'https://site.com/lamp'),
      ],
    );

    expect(data.extras['paginationMode'], 'paged');
    expect(data.extras['page'], 2);
    expect(data.extras['totalPages'], 5);
  });

  test('SeoSchemas.productList infiniteScroll mode works same SEO output', () {
    final paged = SeoSchemas.productList(
      title: 'Products',
      items: const <SeoListItem>[
        SeoListItem(name: 'Lamp', url: 'https://site.com/lamp'),
      ],
    );
    final infinite = SeoSchemas.productList(
      title: 'Products',
      paginationMode: SeoPaginationMode.infiniteScroll,
      items: const <SeoListItem>[
        SeoListItem(name: 'Lamp', url: 'https://site.com/lamp'),
      ],
    );

    expect(infinite.jsonLd, paged.jsonLd);
    expect(infinite.extras['paginationMode'], 'infiniteScroll');
  });

  test('SeoSchemas.categoryPage generates CollectionPage', () {
    final data = SeoSchemas.categoryPage(
      title: 'Chairs',
      description: 'Chair category',
      items: const <SeoListItem>[
        SeoListItem(name: 'Dining Chair', url: 'https://site.com/chair'),
      ],
    );

    expect(data.jsonLd?['@type'], 'CollectionPage');
    expect(data.jsonLd?['name'], 'Chairs');
    expect(data.jsonLd?['description'], 'Chair category');
  });

  test('SeoSchemas.categoryPage generates ItemList', () {
    final data = SeoSchemas.categoryPage(
      title: 'Chairs',
      items: const <SeoListItem>[
        SeoListItem(
          name: 'Dining Chair',
          url: 'https://site.com/chair',
          image: 'https://site.com/chair.png',
          description: 'Wooden chair',
        ),
      ],
    );

    expect(data.jsonLd?['mainEntity'], <String, dynamic>{
      '@type': 'ItemList',
      'itemListElement': <Map<String, dynamic>>[
        <String, dynamic>{
          '@type': 'ListItem',
          'position': 1,
          'url': 'https://site.com/chair',
          'name': 'Dining Chair',
          'image': 'https://site.com/chair.png',
          'description': 'Wooden chair',
        },
      ],
    });
  });

  test('SeoSchemas.categoryPage adds about when category metadata exists', () {
    final data = SeoSchemas.categoryPage(
      title: 'Chairs',
      categoryName: 'Chairs',
      categoryUrl: 'https://site.com/categories/chairs',
      items: const <SeoListItem>[
        SeoListItem(name: 'Dining Chair', url: 'https://site.com/chair'),
      ],
    );

    expect(data.jsonLd?['about'], <String, dynamic>{
      '@type': 'Thing',
      'name': 'Chairs',
      'url': 'https://site.com/categories/chairs',
    });
  });

  test('SeoSchemas.categoryPage positions are correct', () {
    final data = SeoSchemas.categoryPage(
      title: 'Chairs',
      startPosition: 11,
      items: const <SeoListItem>[
        SeoListItem(name: 'Dining Chair', url: 'https://site.com/chair'),
        SeoListItem(name: 'Lounge Chair', url: 'https://site.com/lounge'),
      ],
    );

    final mainEntity = data.jsonLd?['mainEntity'] as Map<String, dynamic>;
    final items = mainEntity['itemListElement'] as List<dynamic>;

    expect((items.first as Map<String, dynamic>)['position'], 11);
    expect((items.last as Map<String, dynamic>)['position'], 12);
  });

  test('SeoSchemas.categoryPage next and prev links are added', () {
    final data = SeoSchemas.categoryPage(
      title: 'Chairs',
      nextPageUrl: 'https://site.com/categories/chairs?page=3',
      previousPageUrl: 'https://site.com/categories/chairs?page=1',
      items: const <SeoListItem>[
        SeoListItem(name: 'Dining Chair', url: 'https://site.com/chair'),
      ],
    );

    expect(data.linkTags, const <SeoLinkTag>[
      SeoLinkTag(
        rel: 'next',
        href: 'https://site.com/categories/chairs?page=3',
      ),
      SeoLinkTag(
        rel: 'prev',
        href: 'https://site.com/categories/chairs?page=1',
      ),
    ]);
  });

  test('SeoSchemas.categoryPage jsonLdOverrides works', () {
    final data = SeoSchemas.categoryPage(
      title: 'Chairs',
      categoryName: 'Chairs',
      items: const <SeoListItem>[
        SeoListItem(name: 'Dining Chair', url: 'https://site.com/chair'),
      ],
      jsonLdOverrides: <String, dynamic>{
        'name': 'Override Chairs',
        'about': <String, dynamic>{'@type': 'Thing', 'name': 'Override'},
      },
    );

    expect(data.jsonLd?['name'], 'Override Chairs');
    expect(data.jsonLd?['about'], <String, dynamic>{
      '@type': 'Thing',
      'name': 'Override',
    });
  });

  test('SeoSchemas.categoryList generates CollectionPage', () {
    final data = SeoSchemas.categoryList(
      title: 'Categories',
      description: 'Browse all categories',
      categories: const <SeoCategoryItem>[
        SeoCategoryItem(name: 'Chairs', url: 'https://site.com/chairs'),
      ],
    );

    expect(data.jsonLd?['@type'], 'CollectionPage');
    expect(data.jsonLd?['name'], 'Categories');
    expect(data.jsonLd?['description'], 'Browse all categories');
  });

  test('SeoSchemas.categoryList generates ItemList', () {
    final data = SeoSchemas.categoryList(
      title: 'Categories',
      categories: const <SeoCategoryItem>[
        SeoCategoryItem(name: 'Chairs', url: 'https://site.com/chairs'),
      ],
    );

    expect(data.jsonLd?['mainEntity'], <String, dynamic>{
      '@type': 'ItemList',
      'itemListElement': <Map<String, dynamic>>[
        <String, dynamic>{
          '@type': 'ListItem',
          'position': 1,
          'url': 'https://site.com/chairs',
          'name': 'Chairs',
        },
      ],
    });
  });

  test('SeoSchemas.categoryList category positions are correct', () {
    final data = SeoSchemas.categoryList(
      title: 'Categories',
      startPosition: 4,
      categories: const <SeoCategoryItem>[
        SeoCategoryItem(name: 'Chairs', url: 'https://site.com/chairs'),
        SeoCategoryItem(name: 'Bedrooms', url: 'https://site.com/bedrooms'),
      ],
    );

    final mainEntity = data.jsonLd?['mainEntity'] as Map<String, dynamic>;
    final items = mainEntity['itemListElement'] as List<dynamic>;

    expect((items.first as Map<String, dynamic>)['position'], 4);
    expect((items.last as Map<String, dynamic>)['position'], 5);
  });

  test('SeoSchemas.categoryList includes category image and description', () {
    final data = SeoSchemas.categoryList(
      title: 'Categories',
      categories: const <SeoCategoryItem>[
        SeoCategoryItem(
          name: 'Chairs',
          url: 'https://site.com/chairs',
          image: 'https://site.com/chairs.png',
          description: 'Dining and lounge chairs',
        ),
      ],
    );

    final mainEntity = data.jsonLd?['mainEntity'] as Map<String, dynamic>;
    final items = mainEntity['itemListElement'] as List<dynamic>;

    expect(items.single, <String, dynamic>{
      '@type': 'ListItem',
      'position': 1,
      'url': 'https://site.com/chairs',
      'name': 'Chairs',
      'image': 'https://site.com/chairs.png',
      'description': 'Dining and lounge chairs',
    });
  });

  test('SeoSchemas.categoryList jsonLdOverrides works', () {
    final data = SeoSchemas.categoryList(
      title: 'Categories',
      categories: const <SeoCategoryItem>[
        SeoCategoryItem(name: 'Chairs', url: 'https://site.com/chairs'),
      ],
      jsonLdOverrides: <String, dynamic>{
        'name': 'Override Categories',
        'mainEntity': <String, dynamic>{
          '@type': 'ItemList',
          'numberOfItems': 1,
        },
      },
    );

    expect(data.jsonLd?['name'], 'Override Categories');
    expect(data.jsonLd?['mainEntity'], <String, dynamic>{
      '@type': 'ItemList',
      'numberOfItems': 1,
    });
  });

  test('SeoSchemas.homePage generates WebPage', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      description: 'Store home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.categories(
          name: 'Categories',
          categories: const <SeoHomeItem>[
            SeoHomeItem(name: 'Chairs', url: 'https://site.com/chairs'),
          ],
        ),
      ],
    );

    expect(data.jsonLd?['@type'], 'WebPage');
    expect(data.jsonLd?['name'], 'Home');
    expect(data.jsonLd?['description'], 'Store home');
  });

  test('SeoSchemas.homePage sections block works', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.sections(
          name: 'Shop by room',
          description: 'Room sections',
          sections: const <SeoHomeItem>[
            SeoHomeItem(name: 'Bedroom', url: 'https://site.com/bedroom'),
          ],
        ),
      ],
    );

    final blocks = data.jsonLd?['hasPart'] as List<dynamic>;
    expect(blocks.single, <String, dynamic>{
      '@context': 'https://schema.org',
      '@type': 'CollectionPage',
      'name': 'Shop by room',
      'description': 'Room sections',
      'mainEntity': <String, dynamic>{
        '@type': 'ItemList',
        'itemListElement': <Map<String, dynamic>>[
          <String, dynamic>{
            '@type': 'ListItem',
            'position': 1,
            'url': 'https://site.com/bedroom',
            'name': 'Bedroom',
          },
        ],
      },
      'additionalType': 'section',
    });
  });

  test('SeoSchemas.homePage divisions block works', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.divisions(
          name: 'Divisions',
          divisions: const <SeoHomeItem>[
            SeoHomeItem(name: 'Furniture', url: 'https://site.com/furniture'),
          ],
        ),
      ],
    );

    final blocks = data.jsonLd?['hasPart'] as List<dynamic>;
    final block = blocks.single as Map<String, dynamic>;
    final mainEntity = block['mainEntity'] as Map<String, dynamic>;

    expect(block['@type'], 'CollectionPage');
    expect(block['name'], 'Divisions');
    expect(block['additionalType'], 'division');
    expect(mainEntity['itemListElement'], <Map<String, dynamic>>[
      <String, dynamic>{
        '@type': 'ListItem',
        'position': 1,
        'url': 'https://site.com/furniture',
        'name': 'Furniture',
      },
    ]);
  });

  test('SeoSchemas.homePage categories block works', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.categories(
          name: 'Categories',
          categories: const <SeoHomeItem>[
            SeoHomeItem(name: 'Chairs', url: 'https://site.com/chairs'),
          ],
        ),
      ],
    );

    final blocks = data.jsonLd?['hasPart'] as List<dynamic>;
    final block = blocks.single as Map<String, dynamic>;

    expect(block['name'], 'Categories');
    expect(block['additionalType'], 'category');
  });

  test('SeoSchemas.homePage product block Top Sellers works', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.products(
          name: 'Top Sellers',
          products: const <SeoHomeItem>[
            SeoHomeItem(
              name: 'Lamp',
              url: 'https://site.com/lamp',
              image: 'https://site.com/lamp.png',
              description: 'Desk lamp',
            ),
          ],
        ),
      ],
    );

    final blocks = data.jsonLd?['hasPart'] as List<dynamic>;
    final block = blocks.single as Map<String, dynamic>;
    final mainEntity = block['mainEntity'] as Map<String, dynamic>;

    expect(block['name'], 'Top Sellers');
    expect(block['additionalType'], 'productList');
    expect(mainEntity['itemListElement'], <Map<String, dynamic>>[
      <String, dynamic>{
        '@type': 'ListItem',
        'position': 1,
        'url': 'https://site.com/lamp',
        'name': 'Lamp',
        'image': 'https://site.com/lamp.png',
        'description': 'Desk lamp',
      },
    ]);
  });

  test('SeoSchemas.homePage multiple product blocks work independently', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.products(
          name: 'Top Sellers',
          products: const <SeoHomeItem>[
            SeoHomeItem(name: 'Lamp', url: 'https://site.com/lamp'),
            SeoHomeItem(name: 'Chair', url: 'https://site.com/chair'),
          ],
        ),
        SeoHomeBlock.products(
          name: 'New Arrivals',
          products: const <SeoHomeItem>[
            SeoHomeItem(name: 'Sofa', url: 'https://site.com/sofa'),
          ],
        ),
      ],
    );

    final blocks = data.jsonLd?['hasPart'] as List<dynamic>;
    final topSellers = blocks.first as Map<String, dynamic>;
    final newArrivals = blocks.last as Map<String, dynamic>;
    final topEntity = topSellers['mainEntity'] as Map<String, dynamic>;
    final newEntity = newArrivals['mainEntity'] as Map<String, dynamic>;
    final topItems = topEntity['itemListElement'] as List<dynamic>;
    final newItems = newEntity['itemListElement'] as List<dynamic>;

    expect(topSellers['name'], 'Top Sellers');
    expect((topItems.last as Map<String, dynamic>)['position'], 2);
    expect(newArrivals['name'], 'New Arrivals');
    expect((newItems.single as Map<String, dynamic>)['position'], 1);
  });

  test('SeoSchemas.homePage custom block works', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.custom(
          name: 'Editorial picks',
          items: const <SeoHomeItem>[
            SeoHomeItem(name: 'Guide', url: 'https://site.com/guide'),
          ],
        ),
      ],
    );

    final blocks = data.jsonLd?['hasPart'] as List<dynamic>;
    final block = blocks.single as Map<String, dynamic>;

    expect(block['name'], 'Editorial picks');
    expect(block['additionalType'], 'custom');
  });

  test('SeoSchemas.homePage jsonLdOverrides works', () {
    final data = SeoSchemas.homePage(
      title: 'Home',
      blocks: <SeoHomeBlock>[
        SeoHomeBlock.categories(
          name: 'Categories',
          categories: const <SeoHomeItem>[
            SeoHomeItem(name: 'Chairs', url: 'https://site.com/chairs'),
          ],
        ),
      ],
      jsonLdOverrides: <String, dynamic>{
        'name': 'Override Home',
        'hasPart': <Map<String, dynamic>>[
          <String, dynamic>{'@type': 'CollectionPage', 'name': 'Override'},
        ],
      },
    );

    expect(data.jsonLd?['name'], 'Override Home');
    expect(data.jsonLd?['hasPart'], <Map<String, dynamic>>[
      <String, dynamic>{'@type': 'CollectionPage', 'name': 'Override'},
    ]);
  });

  test('SeoSchemas.article creates Article JSON-LD', () {
    final publishedAt = DateTime.utc(2026, 1, 2, 3);
    final modifiedAt = DateTime.utc(2026, 1, 3, 4);
    final data = SeoSchemas.article(
      title: 'Article title',
      description: 'Article description',
      image: 'https://site.com/article.png',
      robots: SeoRobots.indexNoFollow,
      keywords: const <String>['article', 'seo'],
      author: 'Writer',
      publishedAt: publishedAt,
      modifiedAt: modifiedAt,
    );

    expect(data.type, 'article');
    expect(data.extras['robots'], 'index, nofollow');
    expect(data.extras['keywords'], 'article, seo');
    expect(data.extras['author'], 'Writer');
    expect(data.jsonLd?['@type'], 'Article');
    expect(data.jsonLd?['headline'], 'Article title');
    expect(data.jsonLd?['description'], 'Article description');
    expect(data.jsonLd?['image'], 'https://site.com/article.png');
    expect(data.jsonLd?['author'], <String, dynamic>{
      '@type': 'Person',
      'name': 'Writer',
    });
    expect(data.jsonLd?['datePublished'], publishedAt.toIso8601String());
    expect(data.jsonLd?['dateModified'], modifiedAt.toIso8601String());
  });

  test('SeoSchemas.article type blogPosting outputs BlogPosting', () {
    final data = SeoSchemas.article(
      title: 'Post',
      articleType: SeoArticleType.blogPosting,
    );

    expect(data.jsonLd?['@type'], 'BlogPosting');
  });

  test('SeoSchemas.faq creates FAQPage JSON-LD', () {
    final data = SeoSchemas.faq(
      title: 'FAQ',
      items: const <SeoFaqItem>[
        SeoFaqItem(question: 'What is this?', answer: 'A test.'),
      ],
    );

    expect(data.jsonLd?['@type'], 'FAQPage');
    expect(data.jsonLd?['mainEntity'], <Map<String, dynamic>>[
      <String, dynamic>{
        '@type': 'Question',
        'name': 'What is this?',
        'acceptedAnswer': <String, dynamic>{
          '@type': 'Answer',
          'text': 'A test.',
        },
      },
    ]);
  });

  test('SeoSchemas.breadcrumb creates BreadcrumbList JSON-LD', () {
    final data = SeoSchemas.breadcrumb(
      title: 'Product',
      items: const <SeoBreadcrumbItem>[
        SeoBreadcrumbItem(name: 'Home', item: 'https://site.com'),
        SeoBreadcrumbItem(name: 'Product', item: 'https://site.com/product'),
      ],
    );

    expect(data.jsonLd?['@type'], 'BreadcrumbList');
    expect(data.jsonLd?['itemListElement'], <Map<String, dynamic>>[
      <String, dynamic>{
        '@type': 'ListItem',
        'position': 1,
        'name': 'Home',
        'item': 'https://site.com',
      },
      <String, dynamic>{
        '@type': 'ListItem',
        'position': 2,
        'name': 'Product',
        'item': 'https://site.com/product',
      },
    ]);
  });

  test('SeoSchemas.localBusiness creates LocalBusiness JSON-LD', () {
    final data = SeoSchemas.localBusiness(
      title: 'Shop page',
      businessName: 'Shop',
      telephone: '+201000000000',
      address: 'Cairo, Egypt',
    );

    expect(data.jsonLd?['@type'], 'LocalBusiness');
    expect(data.jsonLd?['name'], 'Shop');
    expect(data.jsonLd?['telephone'], '+201000000000');
    expect(data.jsonLd?['address'], 'Cairo, Egypt');
  });

  test('SeoSchemas.localBusiness type restaurant outputs Restaurant', () {
    final data = SeoSchemas.localBusiness(
      title: 'Dinner spot',
      businessType: SeoBusinessType.restaurant,
    );

    expect(data.jsonLd?['@type'], 'Restaurant');
  });

  test('Existing old string APIs still work', () {
    final product = SeoSchemas.product(
      title: 'Lamp',
      price: 49.99,
      availability: 'https://schema.org/InStock',
      unitOffers: const <SeoProductUnitOffer>[
        SeoProductUnitOffer(
          name: 'Box',
          price: 49.99,
          availability: 'https://schema.org/PreOrder',
        ),
      ],
    );
    final sitemap = SeoSitemapGenerator.generate(const <SeoSitemapUrl>[
      SeoSitemapUrl(
        loc: 'https://site.com/old',
        // ignore: deprecated_member_use_from_same_package
        changeFrequency: 'weekly',
      ),
    ]);

    final offers = product.jsonLd?['offers'] as List<dynamic>;
    expect(
      (offers.single as Map<String, dynamic>)['availability'],
      'https://schema.org/PreOrder',
    );
    expect(sitemap, contains('<changefreq>weekly</changefreq>'));
  });

  test('Deprecated SeoData.product and SeoData.article still work', () {
    // ignore: deprecated_member_use_from_same_package
    final product = SeoData.product(title: 'Lamp');
    // ignore: deprecated_member_use_from_same_package
    final article = SeoData.article(title: 'Post');

    expect(product.jsonLd?['@type'], 'Product');
    expect(article.jsonLd?['@type'], 'Article');
  });

  test('SeoValidator reports missing title error', () {
    final issues = SeoValidator.validate(
      SeoData(description: 'Description', path: '/page'),
    );

    expect(_issueCodes(issues), contains('title_missing'));
    expect(
      issues.firstWhere((issue) => issue.code == 'title_missing').severity,
      SeoValidationSeverity.error,
    );
  });

  test('SeoValidator reports long title warning', () {
    final issues = SeoValidator.validate(
      SeoData(
        title: List<String>.filled(61, 'a').join(),
        description: 'Description',
        path: '/page',
      ),
    );

    expect(_issueCodes(issues), contains('title_too_long'));
  });

  test('SeoValidator reports missing description warning', () {
    final issues = SeoValidator.validate(
      SeoData(title: 'Title', path: '/page'),
    );

    expect(_issueCodes(issues), contains('description_missing'));
  });

  test('SeoValidator reports long description warning', () {
    final issues = SeoValidator.validate(
      SeoData(
        title: 'Title',
        description: List<String>.filled(161, 'a').join(),
        path: '/page',
      ),
    );

    expect(_issueCodes(issues), contains('description_too_long'));
  });

  test('SeoValidator reports non-absolute image warning', () {
    final issues = SeoValidator.validate(
      SeoData(
        title: 'Title',
        description: 'Description',
        path: '/page',
        image: '/image.png',
      ),
    );

    expect(_issueCodes(issues), contains('image_not_absolute'));
  });

  test('SeoValidator reports missing URL warning', () {
    final issues = SeoValidator.validate(
      SeoData(title: 'Title', description: 'Description'),
      config: SeoConfig.defaults(),
    );

    expect(_issueCodes(issues), contains('url_missing'));
  });

  test('SeoValidator reports product price without currency warning', () {
    final issues = SeoValidator.validate(
      SeoSchemas.product(
        title: 'Lamp',
        description: 'Description',
        path: '/lamp',
        price: 49.99,
      ),
    );

    expect(_issueCodes(issues), contains('product_price_missing_currency'));
  });

  test('SeoValidator reports aggregateRating outside range warning', () {
    final issues = SeoValidator.validate(
      SeoSchemas.product(
        title: 'Lamp',
        description: 'Description',
        path: '/lamp',
        ratingValue: 6,
        reviewCount: 1,
      ),
    );

    expect(_issueCodes(issues), contains('aggregate_rating_out_of_range'));
  });

  test('SeoValidator reports noindex product schema warning', () {
    final issues = SeoValidator.validate(
      SeoSchemas.product(
        title: 'Lamp',
        description: 'Description',
        path: '/lamp',
        robots: SeoRobots.noIndexFollow,
      ),
    );

    expect(_issueCodes(issues), contains('noindex_schema_page'));
  });

  test('SeoValidator reports noindex article schema warning', () {
    final issues = SeoValidator.validate(
      SeoSchemas.article(
        title: 'Article',
        description: 'Description',
        path: '/article',
        robots: SeoRobots.noIndexFollow,
      ),
    );

    expect(_issueCodes(issues), contains('noindex_schema_page'));
  });

  test('service apply sends resolved data to platform', () {
    final platform = _FakeSeoPlatform();
    final service = SeoService(
      config: const SeoConfig(
        siteName: 'Site',
        baseUrl: 'https://site.com/',
        defaultTitle: 'Default title',
      ),
      platform: platform,
    );

    service.apply(SeoData(path: '/products/1', title: 'Product'));

    expect(platform.appliedData, hasLength(1));
    expect(platform.appliedData.single.title, 'Product');
    expect(platform.appliedData.single.url, 'https://site.com/products/1');
    expect(platform.appliedData.single.siteName, 'Site');
  });

  test('service resetToDefault sends default resolved data', () {
    final platform = _FakeSeoPlatform();
    final service = SeoService(
      config: const SeoConfig(
        siteName: 'Site',
        baseUrl: 'https://site.com',
        defaultTitle: 'Default title',
        defaultDescription: 'Default description',
      ),
      platform: platform,
    );

    service.resetToDefault();

    expect(platform.appliedData, hasLength(1));
    expect(platform.appliedData.single.title, 'Default title');
    expect(platform.appliedData.single.description, 'Default description');
    expect(platform.appliedData.single.url, 'https://site.com');
    expect(platform.appliedData.single.siteName, 'Site');
  });

  test('service clearManagedTags calls platform clear', () {
    final platform = _FakeSeoPlatform();
    final service = SeoService(platform: platform);

    service.clearManagedTags();

    expect(platform.clearCount, 1);
  });

  testWidgets('SeoScope exposes config', (tester) async {
    const config = SeoConfig(
      siteName: 'Scoped site',
      baseUrl: 'https://site.com',
    );
    late SeoConfig scopedConfig;

    await tester.pumpWidget(
      SeoScope(
        config: config,
        child: Builder(
          builder: (context) {
            scopedConfig = SeoScope.configOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(scopedConfig, config);
  });

  testWidgets('SeoScope exposes service', (tester) async {
    final service = SeoService();
    late SeoService scopedService;

    await tester.pumpWidget(
      SeoScope(
        config: SeoConfig.defaults(),
        service: service,
        child: Builder(
          builder: (context) {
            scopedService = SeoScope.serviceOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(identical(scopedService, service), isTrue);
  });

  testWidgets('SeoScope serviceOf returns same generated service repeatedly', (
    tester,
  ) async {
    late SeoService firstService;
    late SeoService secondService;

    await tester.pumpWidget(
      SeoScope(
        config: SeoConfig.defaults(),
        child: Builder(
          builder: (context) {
            firstService = SeoScope.serviceOf(context);
            secondService = SeoScope.serviceOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(identical(firstService, secondService), isTrue);
  });

  testWidgets('SeoScope reuses provided service repeatedly', (tester) async {
    final service = SeoService();
    late SeoService firstService;
    late SeoService secondService;

    await tester.pumpWidget(
      SeoScope(
        config: SeoConfig.defaults(),
        service: service,
        child: Builder(
          builder: (context) {
            firstService = SeoScope.serviceOf(context);
            secondService = SeoScope.serviceOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(identical(firstService, service), isTrue);
    expect(identical(secondService, service), isTrue);
  });

  testWidgets('SeoScope fallback helpers do not crash without scope', (
    tester,
  ) async {
    late SeoScope? scope;
    late SeoConfig config;
    late SeoService service;

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          scope = SeoScope.maybeOf(context);
          config = SeoScope.configOf(context);
          service = SeoScope.serviceOf(context);
          return const SizedBox.shrink();
        },
      ),
    );

    expect(scope, isNull);
    expect(config, SeoConfig.defaults());
    expect(service, isA<SeoService>());
  });

  testWidgets('SeoPage does not apply data on non-web', (tester) async {
    final platform = _FakeSeoPlatform();
    final service = SeoService(
      config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
      platform: platform,
    );

    await tester.pumpWidget(
      SeoScope(
        config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
        service: service,
        child: SeoPage(
          data: SeoData(title: 'Initial'),
          child: const SizedBox.shrink(),
        ),
      ),
    );

    expect(platform.appliedData, isEmpty);
  });

  testWidgets('SeoPage does not reapply when data changes on non-web', (
    tester,
  ) async {
    final platform = _FakeSeoPlatform();
    final service = SeoService(
      config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
      platform: platform,
    );

    await tester.pumpWidget(
      SeoScope(
        config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
        service: service,
        child: SeoPage(
          data: SeoData(title: 'Initial'),
          child: const SizedBox.shrink(),
        ),
      ),
    );

    await tester.pumpWidget(
      SeoScope(
        config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
        service: service,
        child: SeoPage(
          data: SeoData(title: 'Updated'),
          child: const SizedBox.shrink(),
        ),
      ),
    );

    expect(platform.appliedData, isEmpty);
  });

  testWidgets('SeoPage does not crash without SeoScope', (tester) async {
    await tester.pumpWidget(
      SeoPage(
        data: SeoData(title: 'No scope'),
        child: const SizedBox.shrink(),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('SeoRoutePage builds child', (tester) async {
    await tester.pumpWidget(
      SeoRoutePage(
        data: SeoData(title: 'Route page'),
        child: const Text('Route child', textDirection: TextDirection.ltr),
      ),
    );

    expect(find.text('Route child'), findsOneWidget);
  });

  testWidgets('SeoRoutePage does not apply SEO on non-web', (tester) async {
    final platform = _FakeSeoPlatform();
    final service = SeoService(
      config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
      platform: platform,
    );

    await tester.pumpWidget(
      SeoScope(
        config: const SeoConfig(siteName: 'Site', baseUrl: 'https://site.com'),
        service: service,
        child: SeoRoutePage(
          data: SeoData(title: 'Route SEO'),
          child: const SizedBox.shrink(),
        ),
      ),
    );

    expect(platform.appliedData, isEmpty);
  });
}

class _FakeSeoPlatform implements SeoPlatform {
  final List<ResolvedSeoData> appliedData = <ResolvedSeoData>[];
  int clearCount = 0;

  @override
  void apply(ResolvedSeoData data) {
    appliedData.add(data);
  }

  @override
  void clearManagedTags() {
    clearCount += 1;
  }
}

Set<String> _issueCodes(List<SeoValidationIssue> issues) {
  return issues.map((issue) => issue.code).toSet();
}
