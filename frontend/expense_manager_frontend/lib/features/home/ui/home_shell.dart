import 'package:flutter/material.dart';
import '../../../core/storage/auth_storage.dart';
import '../../auth/ui/login_screen.dart';
import '../../transactions/ui/tx_list_screen.dart';
import '../../reports/ui/report_screen.dart';
import '../../categories/ui/category_list_screen.dart';
import '../../budgets/ui/budget_list_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int idx = 0;

  final pages = const [
    TxListScreen(),
    ReportScreen(),
    CategoryListScreen(),
    BudgetListScreen(),
  ];

  static const primaryColor = Color(0xFF10B981); // xanh app
  static const logoutColor = Colors.red;

  Future<void> _logout() async {
    await AuthStorage.clear();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: primaryColor,
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          "Expense Manager",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: logoutColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
              ),
              onPressed: () async {
                final ok =
                    await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Đăng xuất"),
                        content: const Text(
                          "Bạn chắc chắn muốn đăng xuất không?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Huỷ"),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: logoutColor,
                            ),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text("Đăng xuất"),
                          ),
                        ],
                      ),
                    ) ??
                    false;

                if (ok) _logout();
              },
              child: const Text(
                "Đăng xuất",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        indicatorColor: primaryColor.withOpacity(0.15),
        onDestinationSelected: (v) => setState(() => idx = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list_alt), label: "Giao dịch"),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: "Báo cáo"),
          NavigationDestination(icon: Icon(Icons.category), label: "Danh mục"),
          NavigationDestination(icon: Icon(Icons.savings), label: "Ngân sách"),
        ],
      ),
    );
  }
}
