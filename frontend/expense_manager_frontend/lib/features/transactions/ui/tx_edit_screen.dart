import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../../categories/data/category_repo.dart';
import '../../categories/models/category.dart';
import '../data/transaction_repo.dart';
import '../models/transaction.dart';

class TxEditScreen extends StatefulWidget {
  final TransactionItem tx;
  const TxEditScreen({super.key, required this.tx});

  @override
  State<TxEditScreen> createState() => _TxEditScreenState();
}

class _TxEditScreenState extends State<TxEditScreen> {
  late Future<List<Category>> futureCats;

  Category? selected;
  late String type;
  late DateTime occurredAt;

  late TextEditingController amountCtrl;
  late TextEditingController noteCtrl;

  bool saving = false;
  String? err;

  @override
  void initState() {
    super.initState();
    futureCats = CategoryRepo().list();
    type = widget.tx.type;
    occurredAt = widget.tx.occurredAt;
    amountCtrl = TextEditingController(
      text: widget.tx.amount.toStringAsFixed(0),
    );
    noteCtrl = TextEditingController(text: widget.tx.note ?? "");
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  Color get typeColor => type == "EXPENSE" ? Colors.red : Colors.green;

  Future<void> pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null) return;

    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(occurredAt),
    );
    if (t == null) return;

    setState(() {
      occurredAt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> submit() async {
    setState(() => err = null);

    final amt = double.tryParse(amountCtrl.text.trim());
    if (selected == null) {
      setState(() => err = "Chọn danh mục");
      return;
    }
    if (amt == null || amt <= 0) {
      setState(() => err = "Nhập số tiền > 0");
      return;
    }

    setState(() => saving = true);
    try {
      await TransactionRepo().update(
        id: widget.tx.id,
        categoryId: selected!.id,
        type: type,
        amount: amt,
        note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        occurredAt: occurredAt,
      );

      if (!mounted) return;
      Navigator.pop(context, true); // ✅ báo reload
    } catch (e) {
      setState(() => err = (e is AppException) ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sửa giao dịch")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<Category>>(
          future: futureCats,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final cats = snap.data!;
            final filtered = cats.where((c) => c.type == type).toList();
            selected ??= filtered.firstWhere(
              (c) => c.id == widget.tx.category.id,
              orElse: () => filtered.first,
            );

            return ListView(
              children: [
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: "Loại"),
                  items: const [
                    DropdownMenuItem(value: "EXPENSE", child: Text("Chi tiêu")),
                    DropdownMenuItem(value: "INCOME", child: Text("Thu nhập")),
                  ],
                  onChanged: (v) {
                    setState(() {
                      type = v!;
                      selected = null;
                    });
                  },
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<Category>(
                  value: selected,
                  decoration: const InputDecoration(labelText: "Danh mục"),
                  items: filtered
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text("${c.icon ?? ""} ${c.name}"),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => selected = v),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Số tiền",
                    prefixIcon: Icon(Icons.attach_money, color: typeColor),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: "Ghi chú",
                    prefixIcon: Icon(Icons.note_outlined),
                  ),
                ),
                const SizedBox(height: 12),

                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text("Thời gian"),
                    subtitle: Text(occurredAt.toString()),
                    trailing: TextButton(
                      onPressed: pickDate,
                      child: const Text("Chọn"),
                    ),
                  ),
                ),

                if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(err!, style: const TextStyle(color: Colors.red)),
                ],

                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: saving ? null : submit,
                    child: Text(saving ? "Đang lưu..." : "Cập nhật"),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
