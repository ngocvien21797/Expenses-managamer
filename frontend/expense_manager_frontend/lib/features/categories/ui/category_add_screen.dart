import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../data/category_repo.dart';
import '../models/category.dart';

class CategoryAddScreen extends StatefulWidget {
  final Category? editCategory; // null = create, !=null = edit
  const CategoryAddScreen({super.key, this.editCategory});

  @override
  State<CategoryAddScreen> createState() => _CategoryAddScreenState();
}

class _CategoryAddScreenState extends State<CategoryAddScreen> {
  final nameCtrl = TextEditingController();
  final iconCtrl = TextEditingController();
  final colorCtrl = TextEditingController();

  String type = "EXPENSE";
  bool saving = false;
  String? err;

  bool get isEdit => widget.editCategory != null;

  @override
  void initState() {
    super.initState();
    final c = widget.editCategory;
    if (c != null) {
      nameCtrl.text = c.name;
      iconCtrl.text = c.icon ?? "";
      colorCtrl.text = c.color ?? "";
      type = c.type;
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    iconCtrl.dispose();
    colorCtrl.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => err = null);

    final name = nameCtrl.text.trim();
    if (name.isEmpty) return setState(() => err = "Nhập tên danh mục nha bro");

    setState(() => saving = true);
    try {
      final repo = CategoryRepo();

      if (!isEdit) {
        final c = Category(
          id: 0,
          userId: 0,
          name: name,
          type: type,
          icon: iconCtrl.text.trim().isEmpty ? null : iconCtrl.text.trim(),
          color: colorCtrl.text.trim().isEmpty ? null : colorCtrl.text.trim(),
          isDefault: false,
        );
        await repo.create(c);
      } else {
        final old = widget.editCategory!;
        final c = Category(
          id: old.id,
          userId: old.userId,
          name: name,
          type: type,
          icon: iconCtrl.text.trim().isEmpty ? null : iconCtrl.text.trim(),
          color: colorCtrl.text.trim().isEmpty ? null : colorCtrl.text.trim(),
          isDefault: old.isDefault,
        );
        await repo.update(old.id, c);
      }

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
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Sửa danh mục" : "Thêm danh mục")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: "EXPENSE", child: Text("Chi tiêu")),
                DropdownMenuItem(value: "INCOME", child: Text("Thu nhập")),
              ],
              onChanged: (v) => setState(() => type = v ?? "EXPENSE"),
              decoration: const InputDecoration(labelText: "Loại"),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Tên danh mục"),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: iconCtrl,
              decoration: const InputDecoration(labelText: "Icon (vd: 🍜)"),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: colorCtrl,
              decoration: const InputDecoration(labelText: "Màu (vd: #FF6B6B)"),
            ),

            if (err != null) ...[
              const SizedBox(height: 10),
              Text(err!, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saving ? null : submit,
                child: Text(
                  saving ? "Đang lưu..." : (isEdit ? "Cập nhật" : "Tạo"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
