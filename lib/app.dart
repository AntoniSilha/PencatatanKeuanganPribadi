import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'features/categories/repositories/category_repository.dart';
import 'features/categories/viewmodels/category_view_model.dart';
import 'features/transactions/repositories/transaction_repository.dart';
import 'features/transactions/viewmodels/transaction_view_model.dart';
import 'features/transactions/views/home_page.dart';

class DuitinApp extends StatelessWidget {
  const DuitinApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: database),
        Provider<CategoryRepository>(
          create: (_) => CategoryRepository(database),
        ),
        Provider<TransactionRepository>(
          create: (context) => TransactionRepository(
            database,
            context.read<CategoryRepository>(),
          ),
        ),
        ChangeNotifierProvider<CategoryViewModel>(
          lazy: false,
          create: (context) =>
          CategoryViewModel(context.read<CategoryRepository>())..load(),
        ),
        ChangeNotifierProvider<TransactionViewModel>(
          lazy: false,
          create: (context) =>
          TransactionViewModel(context.read<TransactionRepository>())
            ..loadMonth(DateTime.now()),
        ),
      ],
      child: MaterialApp(
        title: 'Duitin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('id', 'ID'),
        supportedLocales: const <Locale>[Locale('id', 'ID')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomePage(),
      ),
    );
  }
}