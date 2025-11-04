import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/expense.dart';

class HiveService {
  static const String _boxName = 'expenses';

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(dir.path);
    Hive.registerAdapter(ExpenseAdapter());
    await Hive.openBox<Expense>(_boxName);
  }

  static Box<Expense> get box => Hive.box<Expense>(_boxName);

  // Thêm chi tiêu
  static Future<void> addExpense(Expense expense) async {
    await box.put(expense.id, expense);
  }

  // Xóa chi tiêu
  static Future<void> deleteExpense(String id) async {
    await box.delete(id);
  }

  // Lấy tất cả
  static List<Expense> getAllExpenses() {
    return box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Lọc theo tháng
  static List<Expense> getExpensesByMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    return box.values.where((e) => e.date.isAfter(start) && e.date.isBefore(end)).toList();
  }

  // Tổng tiền theo tháng
  static double getTotalByMonth(DateTime month) {
    return getExpensesByMonth(month).fold(0, (sum, e) => sum + e.amount);
  }

  // Tổng theo danh mục
  static Map<String, double> getCategoryTotals(DateTime month) {
    final expenses = getExpensesByMonth(month);
    final Map<String, double> totals = {};
    for (var e in expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }
}