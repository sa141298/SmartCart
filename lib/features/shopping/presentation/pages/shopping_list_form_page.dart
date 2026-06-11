import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/di/injection.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/domain/repositories/shopping_repository.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/sc_loading_widget.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';

class ShoppingListFormPage extends StatefulWidget {
  final ShoppingListEntity? list;
  final int? listId;
  const ShoppingListFormPage({super.key, this.list, this.listId});

  @override
  State<ShoppingListFormPage> createState() => _ShoppingListFormPageState();
}

class _ShoppingListFormPageState extends State<ShoppingListFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _type = 'biweekly';
  DateTime? _targetDate;
  bool _loading = false;

  bool get _isEditing => widget.list != null || widget.listId != null;

  @override
  void initState() {
    super.initState();
    if (widget.list != null) {
      _fillFields(widget.list!);
    } else if (widget.listId != null) {
      _loadList();
    }
  }

  Future<void> _loadList() async {
    setState(() => _loading = true);
    final repo = getIt<ShoppingRepository>();
    final list = await repo.getListById(widget.listId!);
    if (mounted && list != null) {
      _fillFields(list);
      setState(() => _loading = false);
    }
  }

  void _fillFields(ShoppingListEntity l) {
    _nameController.text = l.name;
    _type = l.type;
    _targetDate = l.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final list = ShoppingListEntity(
      id: widget.list?.id,
      name: _nameController.text.trim(),
      type: _type,
      budgetId: widget.list?.budgetId,
      status: widget.list?.status ?? 'active',
      estimatedTotal: widget.list?.estimatedTotal ?? 0,
      realTotal: widget.list?.realTotal ?? 0,
      targetDate: _targetDate,
      createdAt: widget.list?.createdAt ?? DateTime.now(),
    );
    final cubit = context.read<ShoppingCubit>();
    final ok = _isEditing
        ? await cubit.updateList(list)
        : await cubit.createList(list);
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ScAppBar(
        title: _isEditing ? 'Editar lista' : 'Nueva lista',
        showBack: true,
      ),
      body: _loading
          ? const ScLoadingWidget()
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ScTextField(
              controller: _nameController,
              label: 'Nombre',
              hint: 'Compras quincenales',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(value: 'biweekly', child: Text('Quincenal')),
                DropdownMenuItem(value: 'monthly', child: Text('Mensual')),
                DropdownMenuItem(value: 'occasional', child: Text('Ocasional')),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'biweekly'),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fecha objetivo'),
              subtitle: Text(
                _targetDate == null
                    ? 'Sin fecha'
                    : '${_targetDate!.day}/${_targetDate!.month}/${_targetDate!.year}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today, color: AppColors.primary),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDate: DateTime.now(),
                  );
                  if (date != null) setState(() => _targetDate = date);
                },
              ),
            ),
            const SizedBox(height: 24),
            ScButton(label: _isEditing ? 'Guardar cambios' : 'Guardar', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
