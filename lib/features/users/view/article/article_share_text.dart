/// Full article text without embedded images or their URLs.
String articleShareText(String text) {
  return text
      .replaceAll(
        RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>', caseSensitive: false),
        '',
      )
      .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '')
      .replaceAll(RegExp(r'<img\b[^>]*>', caseSensitive: false), '')
      // A URL on its own line is rendered as an image in ArticleContent.
      .replaceAll(RegExp(r'^\s*https?://\S+\s*$', multiLine: true), '')
      .replaceAll(
        RegExp(
          r'https?://[^\s<>]+?\.(?:png|jpe?g|gif|webp|avif|svg|bmp|heic)(?:\?[^\s<>]*)?(?=[\s<>]|$)',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]*\)'), (m) => m[1]!)
      .replaceAll(
        RegExp(r'<br\s*/?>|</(?:p|div|h[1-6]|li)>', caseSensitive: false),
        '\n',
      )
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .replaceAll(RegExp(r'\n\s*\n+'), '\n\n')
      .trim();
}
