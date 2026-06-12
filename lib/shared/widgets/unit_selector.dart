import 'package:flutter/material.dart';
import 'package:smartcart/core/constants/app_constants.dart';
import 'package:smartcart/shared/models/product_unit.dart';

class UnitSelector extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const UnitSelector({super.key, required this.controller, this.validator});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      validator: validator,
      decoration: const InputDecoration(
        labelText: 'Unidad',
        suffixIcon: Icon(Icons.arrow_drop_down),
      ),
      onTap: () => _showUnitPicker(context),
    );
  }

  void _showUnitPicker(BuildContext context) {
    const all = AppConstants.productUnits;
    final top = all.take(2).toList();
    final rest = all.skip(2).toList();
    final grouped = <String, List<ProductUnit>>{};
    for (final unit in rest) {
      grouped.putIfAbsent(unit.type, () => []).add(unit);
    }
    final typeOrder = ['Peso', 'Volumen', 'Conteo'];

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          minChildSize: 0.3,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 8),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 12),
                const Text('Seleccionar unidad', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const Divider(),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      ...top.map((unit) => _UnitTile(unit: unit, selectedAbbr: controller.text, ctx: ctx, controller: controller)),
                      for (final type in typeOrder) ...[
                        if (grouped.containsKey(type)) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(type, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Theme.of(context).colorScheme.primary)),
                          ),
                          ...grouped[type]!.map((unit) => _UnitTile(unit: unit, selectedAbbr: controller.text, ctx: ctx, controller: controller)),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _UnitTile extends StatelessWidget {
  final ProductUnit unit;
  final String selectedAbbr;
  final BuildContext ctx;
  final TextEditingController controller;

  const _UnitTile({required this.unit, required this.selectedAbbr, required this.ctx, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        unit.abbr == selectedAbbr
            ? Icons.radio_button_checked
            : Icons.radio_button_unchecked,
        color: unit.abbr == selectedAbbr
            ? Theme.of(context).colorScheme.primary
            : null,
      ),
      title: Text('${unit.abbr} - ${unit.name}'),
      subtitle: Text(unit.description, style: const TextStyle(fontSize: 12)),
      onTap: () {
        controller.text = unit.abbr;
        Navigator.pop(ctx);
      },
    );
  }
}
