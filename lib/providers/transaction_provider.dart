import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/transaction.dart';
import '../services/supabase_service.dart';

class TransactionProvider with ChangeNotifier {
  final String _boxName = 'transactions';
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => _transactions;

  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'Income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((t) => t.type == 'Expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentBalance => totalIncome - totalExpenses;

  TransactionProvider() {
    _loadTransactions();
  }

  void _loadTransactions() {
    final box = Hive.box<Transaction>(_boxName);
    _transactions = box.values.toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    final box = Hive.box<Transaction>(_boxName);
    await box.put(transaction.id, transaction);
    
    _loadTransactions();
    
    // Optional Supabase sync layer
    SupabaseService.syncTransactions(_transactions);
  }
}
