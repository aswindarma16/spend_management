import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../globals.dart';
import '../helper/database/database_helper.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nominalController = TextEditingController();

  List<ExpenseCategory> _categories = [];

  final ValueNotifier<bool> _isLoading = ValueNotifier(false);
  final ValueNotifier<String?> _dbErrorMessage = ValueNotifier(null);
  final ValueNotifier<bool> _isFormValid = ValueNotifier(false);
  final ValueNotifier<ExpenseCategory?> _selectedCategoryValueNotifier = ValueNotifier(null);
  final ValueNotifier<DateTime?> _selectedDateValueNotifier = ValueNotifier(null);

  late Future<List<ExpenseCategory>> _expenseCategoriesFuture;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_validateForm);
    _nominalController.addListener(_validateForm);

    _expenseCategoriesFuture = DatabaseHelper().getExpenseCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nominalController.dispose();
    _isLoading.dispose();
    _dbErrorMessage.dispose();
    _isFormValid.dispose();
    _selectedCategoryValueNotifier.dispose();
    _selectedDateValueNotifier.dispose();
    super.dispose();
  }

  void _validateForm() {
    _isFormValid.value = 
        _nameController.text.trim().isNotEmpty &&
        _nominalController.text.trim().isNotEmpty &&
        double.tryParse(_nominalController.text) != null &&
        _selectedCategoryValueNotifier.value != null &&
        _selectedDateValueNotifier.value != null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      _selectedDateValueNotifier.value = picked;
      _validateForm();
    }
  }

  Future<void> _pickCategory() async {
    if (_categories.isEmpty) return;
    final picked = await showModalBottomSheet<ExpenseCategory>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Pilih Kategori",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close)
                    )
                  ],
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (_, index) {
                    final cat = _categories[index];
                    return GestureDetector(
                      onTap: () => Navigator.pop(ctx, cat),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: Colors.white,
                            child: Image.asset(
                              cat.assetIcon,
                              width: 50,
                              height: 50
                            )
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cat.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13)
                          )
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null) {
      _selectedCategoryValueNotifier.value = picked;
      _validateForm();
    }
  }

  Future<void> _save() async {
    _dbErrorMessage.value = null;
    _isLoading.value = true;

    try {
      final expense = Expense(
        name: _nameController.text,
        amount: double.tryParse(_nominalController.text) ?? 0,
        date: _selectedDateValueNotifier.value!,
        category: _selectedCategoryValueNotifier.value!,
      );

      await DatabaseHelper().insertExpense(expense);

      if (!mounted) return;
      _isLoading.value = false;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pengeluaran berhasil disimpan!")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      _isLoading.value = false;
      _dbErrorMessage.value = e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Pengeluaran Baru")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nama Pengeluaran",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<ExpenseCategory>>(
              future: _expenseCategoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text("Failed to load expense category"));
                }

                _categories = snapshot.data ?? [];

                if(_categories.isNotEmpty) {
                  _selectedCategoryValueNotifier.value = _categories.first;
                }

                return GestureDetector(
                  onTap: _pickCategory,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ValueListenableBuilder<ExpenseCategory?>(
                      valueListenable: _selectedCategoryValueNotifier,
                      builder: (context, selectedCategory, _) {
                        return Row(
                          children: [
                            if (selectedCategory != null)
                              Image.asset(selectedCategory.assetIcon, width: 24, height: 24)
                            else
                              const Icon(Icons.category),
                            const SizedBox(width: 12),
                            Expanded(child: Text(selectedCategory?.name ?? "Pilih Kategori")),
                            const Icon(Icons.chevron_right),
                          ],
                        );
                      }
                    ),
                  ),
                );
              }
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<DateTime?>(
                        valueListenable: _selectedDateValueNotifier,
                        builder: (context, selectedDate, _) {
                          return Text(
                            selectedDate == null
                              ? "Tanggal Pengeluaran"
                              : DateFormat('EEEE, d MMMM y', 'id_ID').format(selectedDate));
                        }
                      ),
                    ),
                    const Icon(Icons.calendar_today, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nominal",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<String?>(
              valueListenable: _dbErrorMessage,
              builder: (context, value, _) {
                if (value == null) return const SizedBox.shrink();
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      value,
                      style: const TextStyle(color: Colors.red)
                    ),
                  ),
                );
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _isFormValid,
              builder: (context, isValid, _) {
                return ValueListenableBuilder<bool>(
                  valueListenable: _isLoading,
                  builder: (context, isLoading, _) {
                    return isLoading 
                        ? Center(child: loadingProgressIndicator)
                        : ElevatedButton(
                          onPressed: (!isValid || isLoading) ? null : _save,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Color(0xFF0A97B0),
                            disabledBackgroundColor: Colors.black12,
                          ),
                          child: Text(
                            "Simpan",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white
                            )
                          ),
                        );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
