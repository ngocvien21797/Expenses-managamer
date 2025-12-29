import 'package:flutter/material.dart';
import '../data/transaction_repo.dart';
import '../models/transaction.dart';
import 'tx_add_screen.dart';
import 'tx_edit_screen.dart';

class TxListScreen extends StatefulWidget {
  const TxListScreen({super.key});

  @override
  State<TxListScreen> createState() => _TxListScreenState();
}

class _TxListScreenState extends State<TxListScreen> {
  late Future<List<TransactionItem>> future;

  @override
  void initState() {
    super.initState();
    future = load();
  }

  Future<List<TransactionItem>> load() async {
    final page = await TransactionRepo().list(page: 0, size: 50);
    return page.content;
  }

  Future<void> reload() async {
    setState(() => future = load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Giao dịch")),
      body: FutureBuilder<List<TransactionItem>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text("Lỗi: ${snap.error}"));

          final items = snap.data ?? [];
          if (items.isEmpty)
            return const Center(child: Text("Chưa có giao dịch"));

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final t = items[i];
                final sign = (t.type == "EXPENSE") ? "-" : "+";

                return Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text("Xoá giao dịch?"),
                            content: Text(
                              "Xoá: ${t.category.name} • ${t.amount.toStringAsFixed(0)}",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Huỷ"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text("Xoá"),
                              ),
                            ],
                          ),
                        ) ??
                        false;
                  },
                  onDismissed: (_) async {
                    await TransactionRepo().delete(t.id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text("Đã xoá")));
                    reload();
                  },
                  child: ListTile(
                    onTap: () async {
                      final ok = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(builder: (_) => TxEditScreen(tx: t)),
                      );
                      if (ok == true && mounted) reload();
                    },
                    title: Text("${t.category.icon ?? ""} ${t.category.name}"),
                    subtitle: Text(t.note ?? ""),
                    trailing: Text("$sign${t.amount.toStringAsFixed(0)}"),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const TxAddScreen()),
          );
          if (ok == true && mounted) reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
