/*
FINAL CHECKLIST TO VERIFY:
[ ] Hive saves transactions and survives app restart
[ ] Balance calculates correctly from Hive data
[ ] CoinGecko API loads real prices with loading/error states
[ ] Pull-to-Refresh works on Crypto tab
[ ] Budget limit saved in Hive
[ ] 80% threshold triggers Snackbar
[ ] 100% threshold blocks expense + shows Modal
[ ] Supabase sync layer present but off by default
[ ] Provider used throughout for state management
*/

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/transaction.dart';
import 'providers/transaction_provider.dart';
import 'providers/crypto_provider.dart';
import 'providers/budget_provider.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Adapter
  Hive.registerAdapter(TransactionAdapter());
  
  // Open Box
  await Hive.openBox<Transaction>('transactions');
  await Hive.openBox('budget');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => CryptoProvider()),
        ChangeNotifierProxyProvider<TransactionProvider, BudgetProvider>(
          create: (_) => BudgetProvider(),
          update: (_, txProvider, budgetProvider) => budgetProvider!..update(txProvider),
        ),
      ],
      child: const SmartFinanceApp(),
    ),
  );
}

class SmartFinanceApp extends StatelessWidget {
  const SmartFinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Finance & Crypto Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A),
          primary: const Color(0xFF1E3A8A),
          secondary: const Color(0xFF6366F1),
          surface: const Color(0xFFF8FAFF),
          error: const Color(0xFFEF4444),
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ).copyWith(
          displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          displayMedium: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          displaySmall: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          headlineLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          headlineMedium: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          headlineSmall: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          titleMedium: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          titleSmall: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
      ),
      home: const MainScreen(),
    );
  }
}
