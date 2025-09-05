import 'package:flutter/material.dart';
import '../globals.dart';
import '../helper/database/database_helper.dart';
import '../models/expense.dart';
import 'add_expense_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Expense>> _todayExpensesFuture;
  late Future<List<Expense>> _yesterdayExpensesFuture;
  late Future<double> _todayTotalFuture;
  late Future<double> _monthTotalFuture;
  late Future<List<Map<String, dynamic>>> _monthlyCategoryTotalsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final db = DatabaseHelper();

    _todayTotalFuture = db.getTodayTotalExpense();
    _monthTotalFuture = db.getThisMonthTotal();
    _monthlyCategoryTotalsFuture = db.getMonthlyTotalPerCategory();

    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    _todayExpensesFuture = db.getExpensesByDate(today);
    _yesterdayExpensesFuture = db.getExpensesByDate(yesterday);
  }

  Future<void> _refreshData() async {
    setState(() {
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, User!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Jangan lupa catat keuanganmu setiap hari!',
                  style: TextStyle(color: Colors.black45, fontSize: 14),
                ),
                const SizedBox(height: 16),

                // Summary cards
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        color: const Color(0xFF0A97B0),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pengeluaranmu hari ini',
                                style: TextStyle(color: Colors.white)
                              ),
                              const SizedBox(height: 8),
                              FutureBuilder<double>(
                                future: _todayTotalFuture,
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return const Text(
                                      "Rp. 0",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  }
                                  return Text(
                                    "Rp. ${numberFormatter.format(snapshot.data!)}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        color: const Color(0xFF46B5A7),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pengeluaranmu bulan ini',
                                style: TextStyle(color: Colors.white)
                              ),
                              const SizedBox(height: 8),
                              FutureBuilder<double>(
                                future: _monthTotalFuture,
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return const Text(
                                      "Rp. 0",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  }
                                  return Text(
                                    "Rp. ${numberFormatter.format(snapshot.data!)}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Monthly totals per category
                const Text(
                  'Pengeluaran berdasarkan kategori (bulan ini)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _monthlyCategoryTotalsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: loadingProgressIndicator);
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }
                    final totals = snapshot.data ?? [];
                    if (totals.isEmpty) {
                      return const Text("Belum ada pengeluaran bulan ini");
                    }

                    return SizedBox(
                      height: 130,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: totals.map((entry) {
                            return Row(
                              children: [
                                categoryCard(
                                  entry["name"],
                                  entry["icon"],
                                  entry["total"],
                                ),
                                const SizedBox(width: 12),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Today expense
                const Text(
                  "Hari Ini",
                  style: TextStyle(
                    fontWeight: FontWeight.bold
                  )
                ),
                FutureBuilder<List<Expense>>(
                  future: _todayExpensesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: loadingProgressIndicator);
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }

                    final expenses = snapshot.data ?? [];

                    if (expenses.isEmpty) {
                      return const Text("Belum ada pengeluaran hari ini");
                    }

                    return Column(
                      children: expenses.map((e) {
                        return expenseItem(
                          e.name,
                          e.amount,
                          e.category.assetIcon,
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Yesterday Expense
                const Text(
                  "Kemarin",
                  style: TextStyle(
                    fontWeight: FontWeight.bold
                  )
                ),
                FutureBuilder<List<Expense>>(
                  future: _yesterdayExpensesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: loadingProgressIndicator);
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }

                    final expenses = snapshot.data ?? [];

                    if (expenses.isEmpty) {
                      return const Text("Belum ada pengeluaran kemarin");
                    }

                    return Column(
                      children: expenses.map((e) {
                        return expenseItem(
                          e.name,
                          e.amount,
                          e.category.assetIcon,
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 0,
        backgroundColor: const Color(0xFF0A97B0),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpensePage()),
          );
          _refreshData();
        },
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget categoryCard(String title, String assetImage, double amount) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        padding: const EdgeInsets.all(15.0),
        width: 150,
        height: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              assetImage,
              height: 40,
              fit: BoxFit.contain
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Rp. ${numberFormatter.format(amount)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget expenseItem(String name, double amount, String assetImage) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Image.asset(assetImage, height: 20, fit: BoxFit.contain),
        title: Text(name),
        trailing: Text(
          "Rp. ${numberFormatter.format(amount)}",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }
}
