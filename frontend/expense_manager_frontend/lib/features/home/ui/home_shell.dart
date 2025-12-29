import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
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
