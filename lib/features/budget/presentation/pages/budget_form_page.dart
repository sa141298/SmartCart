import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/features/budget/domain/entities/budget.dart';
import 'package:smartcart/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';
import 'package:smartcart/shared/widgets/sc_button.dart';
import 'package:smartcart/shared/widgets/sc_text_field.dart';

class BudgetFormPage extends StatefulWidget {
  const BudgetFormPage({super.key});

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  String _period = 'monthly';

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final end = _period == 'biweekly'
        ? now.add(const Duration(days: 14))
        : now.add(const Duration(days: 30));
    final budget = BudgetEntity(
      name: _nameController.text.trim(),
      totalAmount: double.parse(_amountController.text),
      period: _period,
      startDate: now,
      endDate: end,
      status: 'active',
      createdAt: now,
    );
    final ok = await context.read<BudgetCubit>().create(budget);
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Nuevo presupuesto', showBack: true),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ScTextField(
              controller: _nameController,
              label: 'Nombre',
              validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            ScTextField(
              controller: _amountController,
              label: 'Monto total',
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || double.tryParse(v) == null) return 'Monto inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _period,
              decoration: const InputDecoration(labelText: 'Periodo'),
              items: const [
                DropdownMenuItem(value: 'biweekly', child: Text('Quincenal')),
                DropdownMenuItem(value: 'monthly', child: Text('Mensual')),
                DropdownMenuItem(value: 'custom', child: Text('Personalizado')),
              ],
              onChanged: (v) => setState(() => _period = v ?? 'monthly'),
            ),
            const SizedBox(height: 24),
            ScButton(label: 'Guardar', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
