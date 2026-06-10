import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/features/shopping/domain/entities/shopping_list.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';

class ShoppingListFormPage extends StatefulWidget {
  const ShoppingListFormPage({super.key});

  @override
  State<ShoppingListFormPage> createState() => _ShoppingListFormPageState();
}

class _ShoppingListFormPageState extends State<ShoppingListFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _type = 'biweekly';
  DateTime? _targetDate;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final list = ShoppingListEntity(
      name: _nameController.text.trim(),
      type: _type,
      status: 'active',
      estimatedTotal: 0,
      realTotal: 0,
      targetDate: _targetDate,
      createdAt: DateTime.now(),
    );
    final ok = await context.read<ShoppingCubit>().createList(list);
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Nueva lista', showBack: true),
      body: Form(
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
            ScButton(label: 'Guardar', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
