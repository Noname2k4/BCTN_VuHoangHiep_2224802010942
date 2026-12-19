import 'package:flutter/material.dart';
import '../../../core/theme/app_surfaces.dart';
import '../../viewmodel/article_viewmodel.dart';
import '../../viewmodel/category_viewmodel.dart';
import '../../models/category_model.dart';
import '../../widgets/app_select_field.dart';

class AddArticlePage extends StatefulWidget {
  const AddArticlePage({super.key});
  @override
  State<AddArticlePage> createState() => _AddArticlePageState();
}

class _AddArticlePageState extends State<AddArticlePage> {
  final _articleVM = ArticleViewModel();
  final _categoryVM = CategoryViewModel();
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  final _contentImageCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  List<CategoryModel> _categories = [];
  String? _selectedCategoryId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final data = await _categoryVM.fetchCategories();
    if (mounted) setState(() => _categories = data);
  }

  @override
  void dispose() {
    for (final controller in [
      _titleCtrl,
      _descCtrl,
      _imageCtrl,
      _contentImageCtrl,
      _contentCtrl,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _articleVM.addArticle(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        image: _imageCtrl.text.trim(),
        contentImage: _contentImageCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        categoryId: _selectedCategoryId,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể đăng bài. Vui lòng thử lại.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    required String hint,
    int maxLines = 1,
    bool requiredField = false,
    bool url = false,
  }) => TextFormField(
    controller: controller,
    enabled: !_loading,
    maxLines: maxLines,
    minLines: maxLines > 1 ? (maxLines > 4 ? 6 : 2) : 1,
    keyboardType: url
        ? TextInputType.url
        : maxLines > 1
        ? TextInputType.multiline
        : TextInputType.text,
    textCapitalization: url
        ? TextCapitalization.none
        : TextCapitalization.sentences,
    validator: requiredField
        ? (value) => value == null || value.trim().isEmpty
              ? 'Vui lòng nhập tiêu đề bài viết'
              : null
        : null,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: maxLines > 1,
      floatingLabelBehavior: FloatingLabelBehavior.always,
    ),
  );

  Widget _section(String number, String title, List<Widget> children) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: AppSurfaces.panel(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  number,
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Thêm bài viết mới')),
    body: Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _section('01', 'Thông tin bài viết', [
                  _field(
                    'Tiêu đề *',
                    _titleCtrl,
                    hint: 'Nhập tiêu đề bài viết',
                    requiredField: true,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  _field(
                    'Mô tả ngắn',
                    _descCtrl,
                    hint: 'Giới thiệu ngắn về nội dung bài viết',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  AppSelectField<String>(
                    label: 'Danh mục',
                    leadingIcon: Icons.category_outlined,
                    initialValue: _selectedCategoryId,
                    hint: 'Chọn danh mục',
                    items: _categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.title),
                          ),
                        )
                        .toList(),
                    onChanged: _loading
                        ? null
                        : (value) =>
                              setState(() => _selectedCategoryId = value),
                  ),
                ]),
                _section('02', 'Hình ảnh', [
                  _field(
                    'Ảnh đại diện (thumbnail)',
                    _imageCtrl,
                    hint: 'https://.../thumbnail.jpg',
                    url: true,
                  ),
                  const SizedBox(height: 20),
                  _field(
                    'Ảnh nội dung',
                    _contentImageCtrl,
                    hint: 'https://.../image.jpg',
                    url: true,
                  ),
                ]),
                _section('03', 'Nội dung', [
                  _field(
                    'Nội dung bài viết',
                    _contentCtrl,
                    hint: 'Bắt đầu viết tại đây...',
                    maxLines: 14,
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SafeArea(
        top: false,
        child: FilledButton.icon(
          onPressed: _loading ? null : _submit,
          icon: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.publish_rounded),
          label: Text(_loading ? 'Đang đăng...' : 'Đăng bài viết'),
        ),
      ),
    ),
  );
}
