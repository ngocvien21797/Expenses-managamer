import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../data/category_repo.dart';
import '../models/category.dart';

class CategoryAddScreen extends StatefulWidget {
  final Category? editCategory;
  const CategoryAddScreen({super.key, this.editCategory});

  @override
  State<CategoryAddScreen> createState() => _CategoryAddScreenState();
}

class _CategoryAddScreenState extends State<CategoryAddScreen> {
  final nameCtrl = TextEditingController();

  String type = "EXPENSE";
  String? selectedIcon;
  String? selectedColor;

  bool saving = false;
  String? err;

  bool get isEdit => widget.editCategory != null;

  final icons = const [
    "🍔",
    "🍜",
    "☕",
    "🍺",
    "🛒",
    "⛽",
    "🚗",
    "🏠",
    "🎮",
    "🎧",
    "📚",
    "🎁",
    "💊",
    "🏥",
    "✈️",
    "💰",
  ];

  final colors = const [
    "#FF6B6B",
    "#F59E0B",
    "#10B981",
    "#3B82F6",
    "#6366F1",
    "#8B5CF6",
    "#EC4899",
    "#6B7280",
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.editCategory;
    if (c != null) {
      nameCtrl.text = c.name;
      type = c.type;
      selectedIcon = c.icon;
      selectedColor = c.color;
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll("#", "");
    return Color(int.parse("FF$hex", radix: 16));
  }

  Future<void> submit() async {
    setState(() => err = null);

    if (nameCtrl.text.trim().isEmpty) {
      setState(() => err = "Nhập tên danh mục");
      return;
    }

    setState(() => saving = true);
    try {
      final category = Category(
        id: isEdit ? widget.editCategory!.id : 0,
        userId: isEdit ? widget.editCategory!.userId : 0,
        name: nameCtrl.text.trim(),
        type: type,
        icon: selectedIcon,
        color: selectedColor,
        isDefault: widget.editCategory?.isDefault ?? false,
      );

      final repo = CategoryRepo();
      if (isEdit) {
        await repo.update(category.id, category);
      } else {
        await repo.create(category);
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
              decoration: const InputDecoration(labelText: "Loại danh mục"),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Tên danh mục"),
            ),

            const SizedBox(height: 20),
            const Text("Chọn icon"),
            const SizedBox(height: 8),

            Wrap(
              spacing: 10,
              children: icons.map((e) {
                final active = selectedIcon == e;
                return GestureDetector(
                  onTap: () => setState(() => selectedIcon = e),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: active ? Colors.green : Colors.grey.shade300,
                        width: active ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 22)),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            const Text("Chọn màu"),
            const SizedBox(height: 8),

            Wrap(
              spacing: 12,
              children: colors.map((hex) {
                final active = selectedColor == hex;
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = hex),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _hexToColor(hex),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? Colors.black : Colors.grey.shade400,
                        width: active ? 3 : 1,
                      ),
                    ),
                    child: active
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),

            if (err != null) ...[
              const SizedBox(height: 16),
              Text(err!, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 24),
            SizedBox(
              height: 48,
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
