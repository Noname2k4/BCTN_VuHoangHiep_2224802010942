import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/article_model.dart';
import '../../models/category_model.dart';
import '../../models/comment_model.dart';
import '../../viewmodel/authen_viewmodel.dart';
import '../../viewmodel/comment_viewmodel.dart';
import '../../widgets/user_avatar.dart';

bool _canModerate(BuildContext context) {
  final user = context.watch<AuthenViewModel>().currentUser;
  return user != null &&
      user.isActive &&
      ['admin', 'mod'].contains(user.role.toLowerCase());
}

class CommentManagerPage extends StatefulWidget {
  const CommentManagerPage({super.key});

  @override
  State<CommentManagerPage> createState() => _CommentManagerPageState();
}

class _CommentManagerPageState extends State<CommentManagerPage> {
  String? _selectedCategoryId;
  final _categoryStream = FirebaseFirestore.instance
      .collection('categories')
      .snapshots();
  final _articleStream = FirebaseFirestore.instance
      .collection('articles')
      .snapshots();

  @override
  Widget build(BuildContext context) {
    if (!_canModerate(context))
      return const Center(child: Text('Bạn không có quyền quản lý bình luận.'));
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Quản lý bình luận',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _categoryStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Không tải được danh mục.');
            }
            final categories =
                snapshot.data?.docs.map(CategoryModel.fromFirestore).toList() ??
                <CategoryModel>[];
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: _selectedCategoryId == null,
                    onSelected: (_) =>
                        setState(() => _selectedCategoryId = null),
                  ),
                  ...categories.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(category.title),
                        selected: _selectedCategoryId == category.id,
                        onSelected: (_) =>
                            setState(() => _selectedCategoryId = category.id),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _articleStream,
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return const Center(
                  child: Text(
                    'Không tải được bài viết.',
                    style: TextStyle(color: Colors.red),
                  ),
                );
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());
              final articles =
                  snapshot.data!.docs
                      .map(ArticleModel.fromFirestore)
                      .where(
                        (article) =>
                            _selectedCategoryId == null ||
                            article.categoryId == _selectedCategoryId,
                      )
                      .toList()
                    ..sort((a, b) => b.date.compareTo(a.date));
              if (articles.isEmpty)
                return const Center(child: Text('Chưa có bài viết nào.'));
              return ListView.separated(
                itemCount: articles.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) => ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 76,
                      height: 56,
                      child: articles[index].image.trim().isEmpty
                          ? _thumbnailPlaceholder(context)
                          : Image.network(
                              articles[index].image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _thumbnailPlaceholder(context),
                            ),
                    ),
                  ),
                  title: Text(
                    articles[index].title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy').format(articles[index].date),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          _ArticleCommentsPage(article: articles[index]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _thumbnailPlaceholder(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const Center(child: Icon(Icons.article_outlined)),
  );
}

class _ArticleCommentsPage extends StatelessWidget {
  final ArticleModel article;
  const _ArticleCommentsPage({required this.article});

  @override
  Widget build(BuildContext context) {
    final permitted = _canModerate(context);
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: !permitted
          ? const Center(child: Text('Bạn không có quyền quản lý bình luận.'))
          : StreamBuilder<List<CommentModel>>(
              stream: CommentViewModel().getComments(article.id),
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Center(
                    child: Text(
                      'Không tải được bình luận.',
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final comments = snapshot.data!;
                if (comments.isEmpty)
                  return const Center(
                    child: Text('Bài viết chưa có bình luận.'),
                  );
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: comments.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, index) => _CommentRow(
                    key: ValueKey(comments[index].id),
                    articleId: article.id,
                    comment: comments[index],
                  ),
                );
              },
            ),
    );
  }
}

class _CommentRow extends StatefulWidget {
  final String articleId;
  final CommentModel comment;
  const _CommentRow({
    super.key,
    required this.articleId,
    required this.comment,
  });
  @override
  State<_CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends State<_CommentRow> {
  bool _deleting = false;
  Future<void> _delete() async {
    setState(() => _deleting = true);
    try {
      await CommentViewModel().deleteComment(
        widget.articleId,
        widget.comment.id,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không xóa được bình luận. Vui lòng thử lại.',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;
    final vm = CommentViewModel();
    return StreamBuilder<Map<String, dynamic>?>(
      stream: comment.userId.isEmpty
          ? vm.legacyProfile(comment.user).asStream()
          : vm.watchProfile(comment.userId),
      builder: (context, snapshot) {
        final name = snapshot.data?['fullName'] as String? ?? comment.user;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: UserAvatar(
            uid: comment.userId.isEmpty
                ? (snapshot.data?['uid'] as String? ?? comment.user)
                : comment.userId,
            name: name,
            image: snapshot.data?['image'] as String? ?? comment.image,
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(comment.text),
              const SizedBox(height: 4),
              Text(
                DateFormat('dd/MM/yyyy HH:mm').format(comment.date),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          trailing: _deleting
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  tooltip: 'Xóa bình luận',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: _delete,
                ),
        );
      },
    );
  }
}
