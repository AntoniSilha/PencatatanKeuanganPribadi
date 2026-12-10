import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  final database = AppDatabase();

  try {
    await database.database;
  } catch (error, stackTrace) {
    debugPrint('Database Duitin gagal dibuka: $error');
    debugPrintStack(stackTrace: stackTrace);

    runApp(_DatabaseStartupErrorApp(message: error.toString()));
    return;
  }

  runApp(DuitinApp(database: database));
}

class _DatabaseStartupErrorApp extends StatelessWidget {
  const _DatabaseStartupErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duitin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.storage_rounded,
                    size: 56,
                    color: AppColors.expense,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Database tidak dapat dibuka',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Duitin membutuhkan penyimpanan lokal untuk menjalankan '
                        'aplikasi. Tutup aplikasi lalu buka kembali. Jika masalah '
                        'berlanjut, periksa ruang penyimpanan perangkat.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}