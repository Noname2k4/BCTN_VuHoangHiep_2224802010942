import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

class SavedWordsTab extends StatelessWidget {
  const SavedWordsTab({super.key});

  Future<void> _delete(
    BuildContext context,
    DocumentReference reference,
  ) async {
    try {
      await reference.delete();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not delete. Try again.',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Sign in to view saved words.'));
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('savedWords')
          .orderBy('savedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Could not load saved words. Try again.',
              style: TextStyle(color: Colors.red),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final words = snapshot.data!.docs;
        if (words.isEmpty) {
          return const Center(child: Text('No saved words or passages yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: words.length,
          separatorBuilder: (_, __) => const Divider(height: 24),
          itemBuilder: (context, index) {
            final data = words[index].data();
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    data['text'] as String? ?? '',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(data['translation'] as String? ?? '')),
                PopupMenuButton<String>(
                  tooltip: 'Options',
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                  onSelected: (action) {
                    if (action == 'delete') {
                      _delete(context, words[index].reference);
                    } else {
                      showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => _EditWordDialog(
                          reference: words[index].reference,
                          text: data['text'] as String? ?? '',
                        ),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _EditWordDialog extends StatefulWidget {
  final DocumentReference<Map<String, dynamic>> reference;
  final String text;

  const _EditWordDialog({required this.reference, required this.text});

  @override
  State<_EditWordDialog> createState() => _EditWordDialogState();
}

class _EditWordDialogState extends State<_EditWordDialog> {
  late final TextEditingController _controller;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Enter a word or passage to save.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final translation = await GoogleTranslator()
          .translate(text, to: 'vi')
          .timeout(const Duration(seconds: 15));
      await widget.reference.update({
        'text': text,
        'translation': translation.text,
      });
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Could not translate or save. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Edit word or passage'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              enabled: !_saving,
              minLines: 1,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'English'),
            ),
            const SizedBox(height: 12),
            const Text('The Vietnamese translation updates when you save.'),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Translating and saving...' : 'Save'),
        ),
      ],
    ),
  );
}
