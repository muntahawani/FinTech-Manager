import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import 'transaction_provider.dart';
import '../services/supabase_service.dart';

class BudgetProvider with ChangeNotifier {
  final String _boxName = 'budget';
  double _currentLimit = 0.0;
  String _lastUpdatedMonth = '';
  
  TransactionProvider? _transactionProvider;

  double get currentLimit => _currentLimit;

  double get totalExpensesThisMonth {
    if (_transactionProvider == null) return 0.0;
    
    final now = DateTime.now();
    final currentMonthStr = DateFormat('yyyy-MM').format(now);
    
    return _transactionProvider!.transactions
        .where((t) => t.type == 'Expense' && DateFormat('yyyy-MM').format(t.dateTime) == currentMonthStr)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get percentageUsed {
    if (_currentLimit <= 0) return 0.0;
    return totalExpensesThisMonth / _currentLimit;
  }

  BudgetProvider() {
    _loadLimit();
  }

  void update(TransactionProvider txProvider) {
    _transactionProvider = txProvider;
    notifyListeners();
  }

  void _loadLimit() {
    final box = Hive.box(_boxName);
    _currentLimit = box.get('monthlyLimit', defaultValue: 0.0) as double;
    _lastUpdatedMonth = box.get('lastUpdatedMonth', defaultValue: '') as String;
    notifyListeners();
  }

  Future<void> saveLimit(double amount) async {
    final box = Hive.box(_boxName);
    final currentMonthStr = DateFormat('yyyy-MM').format(DateTime.now());
    
    await box.put('monthlyLimit', amount);
    await box.put('lastUpdatedMonth', currentMonthStr);
    
    _currentLimit = amount;
    _lastUpdatedMonth = currentMonthStr;
    notifyListeners();
    
    SupabaseService.syncBudgetLimit(amount);
  }
}
