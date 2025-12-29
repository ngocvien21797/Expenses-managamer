import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../../categories/data/category_repo.dart';
import '../../categories/models/category.dart';
import '../data/transaction_repo.dart';

class TxAddScreen extends StatefulWidget {
  const TxAddScreen({super.key});

  @override
  State<TxAddScreen> createState() => _TxAddScreenState();
}

class _TxAddScreenState extends State<TxAddScreen> {
  late Future<List<Category>> futureCats;

  Category? selected;
  String type = "EXPENSE";

  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  DateTime occurredAt = DateTime.now();

  bool saving = false;
  String? err;

  @override
  void initState() {
    super.initState();
    futureCats = CategoryRepo().list();
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null) return;

    if (!mounted) return;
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
      return setState(() => err = "Chọn danh mục đã bro");
    }
    if (amt == null || amt <= 0) {
      return setState(() => err = "Nhập số tiền > 0 nha");
    }

    setState(() => saving = true);
    try {
      await TransactionRepo().create(
        categoryId: selected!.id,
        type: type,
        amount: amt,
        note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        occurredAt: occurredAt,
      );

      if (!mounted) return;
      Navigator.pop(context, true); // báo TxList reload
    } catch (e) {
      setState(() => err = (e is AppException) ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thêm giao dịch")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<Category>>(
          future: futureCats,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) return Center(child: Text("Lỗi: ${snap.error}"));

            final cats = snap.data ?? [];

            // ✅ lọc theo loại
            final filtered = cats.where((c) => c.type == type).toList();

            // ✅ auto chọn category đầu tiên nếu chưa chọn / hoặc chọn sai type
            if ((selected == null || selected!.type != type) &&
                filtered.isNotEmpty) {
              selected = filtered.first;
            }
            if (filtered.isEmpty) {
              selected = null;
            }

            return ListView(
              children: [
                DropdownButtonFormField<String>(
                  value: type,
                  items: const [
                    DropdownMenuItem(value: "EXPENSE", child: Text("Chi tiêu")),
                    DropdownMenuItem(value: "INCOME", child: Text("Thu nhập")),
                  ],
                  onChanged: (v) => setState(() {
                    type = v ?? "EXPENSE";
                    selected = null; // để auto chọn lại theo filtered
                  }),
                  decoration: const InputDecoration(labelText: "Loại"),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<Category>(
                  value: selected,
                  items: filtered.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text("${c.icon ?? ""} ${c.name}"),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selected = v),
                  decoration: const InputDecoration(labelText: "Danh mục"),
                ),

                if (filtered.isEmpty) ...[
                  const SizedBox(height: 6),
                  const Text(
                    "Chưa có danh mục cho loại này. Tạo category trước nhé.",
                    style: TextStyle(color: Colors.red),
                  ),
                ],

                const SizedBox(height: 12),

                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Số tiền"),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: "Ghi chú (optional)",
                  ),
                ),
                const SizedBox(height: 12),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Thời gian"),
                  subtitle: Text(occurredAt.toString()),
                  trailing: TextButton(
                    onPressed: pickDate,
                    child: const Text("Chọn"),
                  ),
                ),

                if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(err!, style: const TextStyle(color: Colors.red)),
                ],

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving ? null : submit,
                    child: Text(saving ? "Đang lưu..." : "Lưu"),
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
