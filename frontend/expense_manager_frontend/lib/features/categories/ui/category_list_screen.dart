import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../data/category_repo.dart';
import '../models/category.dart';
import 'category_add_screen.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen>
    with SingleTickerProviderStateMixin {
  late TabController tab;
  late Future<List<Category>> future;

  @override
  void initState() {
    super.initState();
    tab = TabController(length: 2, vsync: this);
    future = loadAll(); // ✅ load cả 2 loại một lần
  }

  @override
  void dispose() {
    tab.dispose();
    super.dispose();
  }

  // ✅ Không đụng repo/api: gọi 2 lần list(type) rồi gộp
  Future<List<Category>> loadAll() async {
    final res = await Future.wait([
      CategoryRepo().list(type: "EXPENSE"),
      CategoryRepo().list(type: "INCOME"),
    ]);
    final expense = res[0];
    final income = res[1];
    return [...expense, ...income];
  }

  void reload() {
    setState(() => future = loadAll());
  }

  Future<void> editCategory(Category c) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CategoryAddScreen(editCategory: c)),
    );
    if (ok == true && mounted) reload();
  }

  Future<void> deleteCategory(Category c) async {
    if (c.isDefault) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Danh mục mặc định không xoá được nha")),
      );
      return;
    }

    final ok =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Xoá danh mục?"),
            content: Text("Xoá: ${c.name}"),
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

    if (ok != true) return;

    try {
      await CategoryRepo().delete(c.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Đã xoá")));
      reload();
    } catch (e) {
      final msg = (e is AppException) ? e.message : e.toString();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi: $msg")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Danh mục"),
        bottom: TabBar(
          controller: tab,
          tabs: const [
            Tab(text: "Chi"),
            Tab(text: "Thu"),
          ],
        ),
      ),
      body: FutureBuilder<List<Category>>(
        future: future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text("Lỗi: ${snap.error}"));

          final all = snap.data ?? [];
          final expense = all.where((c) => c.type == "EXPENSE").toList();
          final income = all.where((c) => c.type == "INCOME").toList();

          return TabBarView(
            controller: tab,
            children: [_buildList(expense), _buildList(income)],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const CategoryAddScreen()),
          );
          if (ok == true && mounted) reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(List<Category> items) {
    if (items.isEmpty) {
      return const Center(child: Text("Không có danh mục"));
    }

    // RefreshIndicator cần 1 scrollable
    return RefreshIndicator(
      onRefresh: () async => reload(),
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final c = items[i];

          final tile = ListTile(
            leading: Text(c.icon ?? "•", style: const TextStyle(fontSize: 20)),
            title: Text(c.name),
            subtitle: Text(c.type),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (c.isDefault) const Icon(Icons.lock, size: 18),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => editCategory(c),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => deleteCategory(c),
                ),
              ],
            ),
            onTap: () => editCategory(c),
          );

          // default: không cho swipe
          if (c.isDefault) return tile;

          return Dismissible(
            key: ValueKey("cat_${c.id}"),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (_) async {
              await deleteCategory(c);
              return false; // deleteCategory tự reload rồi
            },
            child: tile,
          );
        },
      ),
    );
  }
}
