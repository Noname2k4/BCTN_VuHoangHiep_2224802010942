import 'dart:async';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

class TranslatableText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  const TranslatableText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.justify,
  });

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

  Future<void> _storeSelection(String selected, String translated) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Sign in to save words or passages.');
    }
    // Retrying a delayed write updates the same document instead of duplicating it.
    final id = base64Url.encode(utf8.encode(selected)).replaceAll('=', '');
    if (utf8.encode(id).length > 1400) {
      throw StateError('Select a shorter word or passage to save.');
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
        })
        .timeout(const Duration(seconds: 15));
  }

  String _saveError(Object error) {
    if (error is TimeoutException) {
      return 'Save has not been confirmed. Check your connection and try again. '
          'It may still appear in Saved words when the connection returns.';
    }
    if (error is StateError) return error.message.toString();
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'Saving was denied. Check your account and saved words access permissions.';
    }
    return 'Could not save. Check your connection and try again.';
  }

  Future<void> _saveSelection(
    ScaffoldMessengerState? messenger,
    String selected,
  ) async {
    try {
      final translated = await _translate(selected);
      await _storeSelection(selected, translated);
      if (messenger?.mounted != true) return;
      messenger!.showSnackBar(
        const SnackBar(content: Text('Added to saved words.')),
      );
    } catch (error, stack) {
      debugPrint('Saving selection failed: $error\n$stack');
      if (messenger?.mounted != true) return;
      messenger!.showSnackBar(
        SnackBar(
          content: Text(
            _saveError(error),
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  void _showTranslation(BuildContext context, String selected) {
    final translation = _translate(selected);
    var saving = false;
    var saved = false;
    String? saveError;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => FutureBuilder<String>(
          future: translation,
          builder: (dialogContext, snapshot) => AlertDialog(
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
                  if (snapshot.connectionState != ConnectionState.done)
                    const Center(child: CircularProgressIndicator())
                  else if (snapshot.hasError)
                    const Text(
                      'Could not translate. Check your connection and try again.',
                      style: TextStyle(color: Colors.red),
                    )
                  else
                    SelectableText(snapshot.data ?? ''),
                  if (saveError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        saveError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Close'),
              ),
              TextButton(
                onPressed:
                    saving || saved || !snapshot.hasData || snapshot.hasError
                    ? null
                    : () async {
                        setDialogState(() {
                          saving = true;
                          saveError = null;
                        });
                        try {
                          // Save the displayed translation without translating again.
                          await _storeSelection(selected, snapshot.data!);
                          if (dialogContext.mounted) {
                            setDialogState(() => saved = true);
                          }
                        } catch (error, stack) {
                          debugPrint(
                            'Saving translated selection failed: $error\n$stack',
                          );
                          if (dialogContext.mounted) {
                            setDialogState(() => saveError = _saveError(error));
                          }
                        } finally {
                          if (dialogContext.mounted) {
                            setDialogState(() => saving = false);
                          }
                        }
                      },
                child: Text(
                  saving
                      ? 'Saving...'
                      : saved
                      ? 'Saved'
                      : 'Save',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SelectableText(
    text,
    style: style,
    textAlign: textAlign,
    contextMenuBuilder: (selectionContext, editableTextState) {
      final value = editableTextState.textEditingValue;
      final selected = value.selection.textInside(value.text).trim();
      // Capture the messenger while the selection menu is still attached.
      final messenger = ScaffoldMessenger.maybeOf(context);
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
                _saveSelection(messenger, selected);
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
