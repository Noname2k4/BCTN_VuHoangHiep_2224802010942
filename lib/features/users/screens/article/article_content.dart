import 'translatable_text.dart';
import 'package:flutter/material.dart';

/// Accepts Markdown images or an image URL on its own line.
class ArticleContent extends StatelessWidget {
  final String content;

  const ArticleContent({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final pattern = RegExp(
      r'!\[[^\]]*\]\((https?://[^\s)]+)\)|^\s*(https?://\S+)\s*$',
      multiLine: true,
    );
    final children = <Widget>[];
    void addText(String text) {
      if (text.trim().isEmpty) return;
      children.add(
        TranslatableText(
          text.trim(),
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      );
    }

    var offset = 0;
    for (final match in pattern.allMatches(content)) {
      addText(content.substring(offset, match.start));
      final url = (match.group(1) ?? match.group(2))!;
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Image.network(
            url,
            width: double.infinity,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const SizedBox(
                    height: 160,
                    child: Center(child: CircularProgressIndicator()),
                  ),
            errorBuilder: (context, error, stack) => const SizedBox(
              height: 100,
              child: Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
        ),
      );
      offset = match.end;
    }
    addText(content.substring(offset));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
