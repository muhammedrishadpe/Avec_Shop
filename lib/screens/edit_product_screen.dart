import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product.dart';
import '../providers/products_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_image.dart';

/// Add a new product (no route argument) or edit one (product id as argument).
class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key});

  static const routeName = '/edit-product';

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _form = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _priceFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  final _imageUrlFocus = FocusNode();

  String? _editingId;
  bool _isInit = true;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) return;
    _isInit = false;

    final productId = ModalRoute.of(context)?.settings.arguments as String?;
    if (productId == null) return;

    final product = context.read<ProductsProvider>().findById(productId);
    if (product == null) return;

    _editingId = product.id;
    _titleController.text = product.title;
    _priceController.text = product.price.toStringAsFixed(2);
    _descriptionController.text = product.description;
    _imageUrlController.text = product.imageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _priceFocus.dispose();
    _descriptionFocus.dispose();
    _imageUrlFocus.dispose();
    super.dispose();
  }

  static double? _parsePrice(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  static bool _isValidImageUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!(_form.currentState?.validate() ?? false)) return;

    final products = context.read<ProductsProvider>();
    final navigator = Navigator.of(context);

    final product = Product(
      id: _editingId ?? '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      price: _parsePrice(_priceController.text)!,
      imageUrl: _imageUrlController.text.trim(),
    );

    setState(() => _isSaving = true);
    try {
      if (_editingId != null) {
        await products.updateProduct(_editingId!, product);
      } else {
        await products.addProduct(product);
      }
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Product not saved'),
          content: Text(
            'Your changes are still here, so you can try again.\n\n$error',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit product' : 'New product'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: _isValidImageUrl(_imageUrlController.text)
                            ? ProductImage(
                                url: _imageUrlController.text.trim(),
                                title: _titleController.text,
                                initialSize: 80,
                              )
                            : const _ImageHint(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}), // preview initial
                      onFieldSubmitted: (_) => _priceFocus.requestFocus(),
                      validator: (value) => (value == null || value.trim().isEmpty)
                          ? 'Enter a product name.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      focusNode: _priceFocus,
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: '€ ',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) => _descriptionFocus.requestFocus(),
                      validator: (value) {
                        final price = _parsePrice(value ?? '');
                        if (price == null) return 'Enter a price, for example 19.99.';
                        if (price <= 0) return 'The price must be more than zero.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      focusNode: _descriptionFocus,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 6,
                      keyboardType: TextInputType.multiline,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Enter a short description.';
                        if (text.length < 10) {
                          return 'Use at least 10 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _imageUrlController,
                      focusNode: _imageUrlFocus,
                      decoration: const InputDecoration(
                        labelText: 'Image URL',
                        hintText: 'https://…',
                      ),
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}), // live preview
                      onFieldSubmitted: (_) => _save(),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Enter a link to the product photo.';
                        if (!_isValidImageUrl(text)) {
                          return 'Use a full link that starts with http:// or https://.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.4, color: Colors.white),
                            )
                          : Text(isEditing ? 'Save changes' : 'Add to shop'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageHint extends StatelessWidget {
  const _ImageHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, size: 40, color: AppColors.muted),
          const SizedBox(height: 10),
          Text(
            'Paste an image link below to see a preview',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
