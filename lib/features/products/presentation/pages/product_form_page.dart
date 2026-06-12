import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/features/products/domain/entities/product.dart';
import 'package:smartcart/features/products/domain/repositories/product_repository.dart';
import 'package:smartcart/features/products/presentation/cubit/products_cubit.dart';
import 'package:smartcart/shared/models/category.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';
import 'package:smartcart/shared/widgets/sc_photo_picker.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';
import 'package:smartcart/shared/widgets/unit_selector.dart';

class ProductFormPage extends StatefulWidget {
  final int? productId;
  final String? initialName;

  const ProductFormPage({super.key, this.productId, this.initialName});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _unitController = TextEditingController(text: 'unidad');
  final _notesController = TextEditingController();
  final _minStockController = TextEditingController(text: '1');

  String _selectedCategory = ProductCategory.other.value;
  String? _imagePath;
  DateTime? _createdAt;
  bool _isLoading = true;
  bool _isSaving = false;

  bool get _isEditing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadProduct();
    } else {
      if (widget.initialName != null) {
        _nameController.text = widget.initialName!;
      }
      _isLoading = false;
    }
  }

  Future<void> _loadProduct() async {
    final product =
        await getIt<ProductRepository>().getProductById(widget.productId!);
    if (!mounted) return;

    if (product == null) {
      context.pop();
      return;
    }

    _nameController.text = product.name;
    _brandController.text = product.brand ?? '';
    _priceController.text = product.estimatedPrice.toString();
    _unitController.text = product.unit;
    _notesController.text = product.notes ?? '';
    _minStockController.text = product.minStock.toString();
    _selectedCategory = product.category;
    _imagePath = product.imagePath;
    _createdAt = product.createdAt;

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _unitController.dispose();
    _notesController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final product = Product(
      id: widget.productId,
      name: _nameController.text.trim(),
      category: _selectedCategory,
      brand: _brandController.text.trim().isEmpty
          ? null
          : _brandController.text.trim(),
      estimatedPrice: double.parse(_priceController.text.trim()),
      unit: _unitController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      imagePath: _imagePath,
      minStock: int.parse(_minStockController.text.trim()),
      createdAt: _createdAt ?? now,
      updatedAt: now,
    );

    await context.read<ProductsCubit>().saveProduct(product);

    if (!mounted) return;
    setState(() => _isSaving = false);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: ScAppBar(
          title: _isEditing ? 'Editar producto' : 'Nuevo producto',
          showBack: true,
        ),
        body: const ScLoadingWidget(),
      );
    }

    return Scaffold(
      appBar: ScAppBar(
        title: _isEditing ? 'Editar producto' : 'Nuevo producto',
        showBack: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Foto ---
            ScPhotoPicker(
              currentImagePath: _imagePath,
              onImageSelected: (path) => setState(() => _imagePath = path),
            ),
            const SizedBox(height: 20),

            // --- Nombre ---
            ScTextField(
              controller: _nameController,
              label: 'Nombre',
              hint: 'Ej: Leche entera',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es requerido';
                }
                if (value.trim().length > 100) {
                  return 'Máximo 100 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // --- Categoría ---
            Builder(builder: (context) {
              final categories = context.select<CategoryCubit, List<CategoryEntity>>(
                (c) => c.state is CategoriesLoaded ? (c.state as CategoriesLoaded).categories : [],
              );
              if (_selectedCategory.isEmpty && categories.isNotEmpty) {
                _selectedCategory = categories.first.name;
              }
              return DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                ),
                items: categories
                    .map(
                      (cat) => DropdownMenuItem(
                        value: cat.name,
                        child: Text(cat.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              );
            }),
            const SizedBox(height: 16),

            // --- Marca ---
            ScTextField(
              controller: _brandController,
              label: 'Marca',
              hint: 'Opcional',
            ),
            const SizedBox(height: 16),

            // --- Precio ---
            ScTextField(
              controller: _priceController,
              label: 'Precio estimado',
              hint: '0.00',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              prefix: const Padding(
                padding: EdgeInsets.only(left: 12, top: 12),
                child: Text('RD\$', style: TextStyle(fontSize: 16)),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El precio es requerido';
                }
                final price = double.tryParse(value.trim());
                if (price == null || price < 0) {
                  return 'Ingresa un precio válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // --- Unidad ---
            UnitSelector(
              controller: _unitController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La unidad es requerida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // --- Stock mínimo ---
            ScTextField(
              controller: _minStockController,
              label: 'Stock mínimo',
              hint: '1',
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El stock mínimo es requerido';
                }
                final stock = int.tryParse(value.trim());
                if (stock == null || stock < 0) {
                  return 'Ingresa un valor válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // --- Notas ---
            ScTextField(
              controller: _notesController,
              label: 'Notas',
              hint: 'Información adicional (opcional)',
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // --- Guardar ---
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                  : Text(_isEditing ? 'Guardar cambios' : 'Crear producto'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
