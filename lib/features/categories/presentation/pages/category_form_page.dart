import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/categories/domain/entities/category.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_cubit.dart';
import 'package:smartcart/features/categories/presentation/cubit/category_state.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';

class CategoryFormPage extends StatefulWidget {
  final int? categoryId;
  const CategoryFormPage({super.key, this.categoryId});

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '0');
  Color _selectedColor = AppColors.catOther;
  bool _isEditing = false;

  static const _colorOptions = [
    AppColors.catMeat,
    AppColors.catDairy,
    AppColors.catGrains,
    AppColors.catCleaning,
    AppColors.catFruits,
    AppColors.catPersonal,
    AppColors.catOther,
    Color(0xFF845EF7),
    Color(0xFF20C997),
    Color(0xFFFF6B6B),
    Color(0xFF4DABF7),
    Color(0xFFFCC419),
    Color(0xFF69DB7C),
    Color(0xFFE599F7),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) {
      _isEditing = true;
      final state = context.read<CategoryCubit>().state;
      if (state is CategoriesLoaded) {
        final cat = state.categories.where((c) => c.id == widget.categoryId).firstOrNull;
        if (cat != null) {
          _nameController.text = cat.name;
          _displayNameController.text = cat.displayName;
          _sortOrderController.text = cat.sortOrder.toString();
          _selectedColor = Color(cat.colorValue);
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _displayNameController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final entity = CategoryEntity(
      id: widget.categoryId,
      name: _nameController.text.trim().toLowerCase().replaceAll(' ', '_'),
      displayName: _displayNameController.text.trim(),
      colorValue: _selectedColor.toARGB32(),
      sortOrder: int.tryParse(_sortOrderController.text) ?? 0,
    );

    final cubit = context.read<CategoryCubit>();
    final ok = _isEditing
        ? await cubit.update(entity)
        : await cubit.create(entity);
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ScAppBar(
        title: _isEditing ? 'Editar categoría' : 'Nueva categoría',
        showBack: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ScTextField(
              controller: _nameController,
              label: 'Identificador',
              hint: 'ej: lacteos',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            ScTextField(
              controller: _displayNameController,
              label: 'Nombre para mostrar',
              hint: 'ej: Lácteos',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            ScTextField(
              controller: _sortOrderController,
              label: 'Orden',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Text('Color', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorOptions.map((color) {
                final selected = _selectedColor.toARGB32() == color.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? Border.all(color: Colors.black54, width: 3)
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ScButton(label: _isEditing ? 'Guardar cambios' : 'Crear', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
