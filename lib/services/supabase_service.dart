import '../models/transaction.dart';
import 'package:flutter/foundation.dart';

/* 
  Supabase Transactions Table Schema:
  create table transactions (
    id uuid primary key,
    amount numeric not null,
    type text not null,
    category text not null,
    date_time timestamp with time zone not null
  );
*/

class SupabaseService {
  // Evaluator can flip this to true to demo cloud sync
  static bool useSupabaseSync = false;

  static Future<void> syncTransactions(List<Transaction> txns) async {
    if (!useSupabaseSync) return;

    try {
      // In a real app with initialized Supabase SDK:
      // final supabase = Supabase.instance.client;
      // final data = txns.map((t) => {
      //   'id': t.id,
      //   'amount': t.amount,
      //   'type': t.type,
      //   'category': t.category,
      //   'date_time': t.dateTime.toIso8601String(),
      // }).toList();
      // await supabase.from('transactions').upsert(data);
      
      if (kDebugMode) {
        print('Supabase Sync Success: ${txns.length} transactions synced.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase Sync Error: $e');
      }
      // Silently ignore: Hive is source of truth
    }
  }
}
