enum SeoArticleType {
  article('Article'),
  blogPosting('BlogPosting'),
  newsArticle('NewsArticle'),
  techArticle('TechArticle');

  const SeoArticleType(this.schemaType);

  final String schemaType;
}
