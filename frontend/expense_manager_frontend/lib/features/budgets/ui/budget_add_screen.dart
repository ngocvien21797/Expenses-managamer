import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../../categories/data/category_repo.dart';
import '../../categories/models/category.dart';
import '../data/budget_repo.dart';

class BudgetAddScreen extends StatefulWidget {
  final DateTime month; // ngày 01
  const BudgetAddScreen({super.key, required this.month});

  @override
  State<BudgetAddScreen> createState() => _BudgetAddScreenState();
}

class _BudgetAddScreenState extends State<BudgetAddScreen> {
  late Future<List<Category>> futureCats;

  List<Category> _cachedExpenseCats = [];

  Category? selected;
  bool overall = false;
  final amountCtrl = TextEditingController();

  bool saving = false;
  String? err;

  @override
  void initState() {
    super.initState();

    futureCats = CategoryRepo().list().then((all) {
      _cachedExpenseCats = all.where((c) => c.type == "EXPENSE").toList();

      if (!overall && selected == null && _cachedExpenseCats.isNotEmpty) {
        selected = _cachedExpenseCats.first;
      }
      return all;
    });
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    super.dispose();
  }

  String monthStart() =>
      "${widget.month.year.toString().padLeft(4, '0')}-${widget.month.month.toString().padLeft(2, '0')}-01";

  void toggleOverall(bool v) {
    setState(() {
      overall = v;
      err = null;

      if (overall) {
        selected = null;
      } else {
        if (selected == null && _cachedExpenseCats.isNotEmpty) {
          selected = _cachedExpenseCats.first;
        }
      }
    });
  }

  Future<void> submit() async {
    setState(() => err = null);

    final amt = double.tryParse(amountCtrl.text.trim());
    if (amt == null || amt <= 0) {
      setState(() => err = "Nhập amount > 0 nha");
      return;
    }

    if (!overall && selected == null) {
      setState(() => err = "Chọn danh mục hoặc bật 'Tổng chi'");
      return;
    }

    setState(() => saving = true);
    try {
      await BudgetRepo().create(
        monthStart: monthStart(),
        period: "MONTH",
        amount: amt,
        categoryId: overall ? null : selected!.id,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => err = (e is AppException) ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = _cachedExpenseCats;

    return Scaffold(
      appBar: AppBar(title: const Text("Tạo ngân sách")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<Category>>(
          future: futureCats,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) return Center(child: Text("Lỗi: ${snap.error}"));

            return ListView(
              children: [
                Text(
                  "Tháng: ${monthStart()}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                SwitchListTile(
                  value: overall,
                  onChanged: toggleOverall,
                  title: const Text("Ngân sách tổng (Tổng chi)"),
                  contentPadding: EdgeInsets.zero,
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<Category>(
                  value: overall ? null : selected,
                  items: cats
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text("${c.icon ?? ""} ${c.name}"),
                        ),
                      )
                      .toList(),
                  onChanged: overall
                      ? null
                      : (v) => setState(() => selected = v),
                  decoration: const InputDecoration(
                    labelText: "Danh mục (chi tiêu)",
                  ),
                ),

                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Số tiền ngân sách",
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
