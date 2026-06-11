import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/utils/currency_formatter.dart';
import 'package:smartcart/core/utils/date_formatter.dart';
import 'package:smartcart/features/shopping/domain/entities/purchase_history.dart';
import 'package:smartcart/features/shopping/presentation/cubit/shopping_cubit.dart';
import 'package:smartcart/shared/widgets/sc_app_bar.dart';

class AllPurchaseHistoryPage extends StatefulWidget {
  const AllPurchaseHistoryPage({super.key});

  @override
  State<AllPurchaseHistoryPage> createState() => _AllPurchaseHistoryPageState();
}

class _AllPurchaseHistoryPageState extends State<AllPurchaseHistoryPage> {
  List<PurchaseHistoryEntity>? _history;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final history = await context.read<ShoppingCubit>().getAllPurchaseHistory();
      if (mounted) setState(() => _history = history);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ScAppBar(title: 'Todas las compras', showBack: true),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.3),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!, style: const TextStyle(color: AppColors.danger), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _load, child: const Text('Reintentar')),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_history == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_history!.isEmpty) {
      return const Center(child: Text('No hay compras registradas'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _history!.length,
        itemBuilder: (context, i) => _buildCard(_history![i]),
      ),
    );
  }

  Widget _buildCard(PurchaseHistoryEntity entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey(entry.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: AppColors.danger,
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (_) => showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Eliminar'),
            content: Text('¿Eliminar compra de "${entry.listName}" del ${DateFormatter.formatShort(entry.purchasedAt)}?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Eliminar', style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ),
        ),
        onDismissed: (_) {
          context.read<ShoppingCubit>().deletePurchaseHistory(entry.id!);
          setState(() => _history!.remove(entry));
        },
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.green,
            child: Icon(Icons.check, color: Colors.white),
          ),
          title: Text(entry.listName),
          subtitle: Text(DateFormatter.formatRelative(entry.purchasedAt)),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(entry.totalAmount),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Text(
                '${entry.items.length} artículos',
                style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          onTap: () => context.push('/purchases/${entry.id}', extra: entry),
        ),
      ),
    );
  }
}
