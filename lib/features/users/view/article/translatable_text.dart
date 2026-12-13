import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

class TranslatableText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const TranslatableText(this.text, {super.key, this.style});

  Future<String> _translate(String selected) async {
    try {
      final result = await GoogleTranslator()
          .translate(selected, to: 'vi')
          .timeout(const Duration(seconds: 15));
      return result.text;
    } catch (_) {
      throw Exception(
        'Could not translate. Check your connection and try again.',
      );
    }
  }

  Future<void> _saveSelection(BuildContext context, String selected) async {
    final user = FirebaseAuth.instance.currentUser;
    final messenger = ScaffoldMessenger.of(context);
    if (user == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sign in to save words or passages.')),
      );
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Translating and saving...')),
    );
    try {
      final translated = await _translate(selected);
      // Deterministic ID prevents duplicate saves of the same selection.
      final id = base64Url.encode(utf8.encode(selected)).replaceAll('=', '');
      if (utf8.encode(id).length > 1400) {
        throw Exception('selection-too-long');
      }
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('savedWords')
          .doc(id)
          .set({
            'text': selected,
            'translation': translated,
            'savedAt': FieldValue.serverTimestamp(),
          });
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('Added to saved words.')),
      );
    } catch (_) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save. Check your connection or select a shorter passage.',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  void _showTranslation(BuildContext context, String selected) {
    final translation = _translate(selected);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Translate to Vietnamese'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                selected,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              FutureBuilder<String>(
                future: translation,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Text(
                      'Could not translate. Check your connection and try again.',
                      style: TextStyle(color: Colors.red),
                    );
                  }
                  return SelectableText(snapshot.data ?? '');
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SelectableText(
    text,
    style: style,
    textAlign: TextAlign.justify,
    contextMenuBuilder: (context, editableTextState) {
      final value = editableTextState.textEditingValue;
      final selected = value.selection.textInside(value.text).trim();
      return AdaptiveTextSelectionToolbar.buttonItems(
        anchors: editableTextState.contextMenuAnchors,
        buttonItems: [
          if (selected.isNotEmpty)
            ContextMenuButtonItem(
              label: 'Translate',
              onPressed: () {
                editableTextState.hideToolbar();
                _showTranslation(context, selected);
              },
            ),
          if (selected.isNotEmpty)
            ContextMenuButtonItem(
              label: selected.split(RegExp(r'\s+')).length == 1
                  ? 'Save word'
                  : 'Save passage',
              onPressed: () {
                editableTextState.hideToolbar();
                _saveSelection(context, selected);
              },
            ),
          ContextMenuButtonItem(
            label: 'Copy',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: selected));
              editableTextState.hideToolbar();
            },
          ),
        ],
      );
    },
  );
}
