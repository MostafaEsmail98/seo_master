const SEO_BOT_PATTERNS = [
  /googlebot/i,
  /bingbot/i,
  /facebookexternalhit/i,
  /twitterbot/i,
  /linkedinbot/i,
  /whatsapp/i,
  /telegrambot/i,
  /discordbot/i,
  /slackbot/i
];

export function isSeoBot(userAgent: string): boolean {
  return SEO_BOT_PATTERNS.some((pattern) => pattern.test(userAgent));
}
