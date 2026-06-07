import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:krishe_mrv_courier/core/theme/app_theme.dart';
import 'package:krishe_mrv_courier/features/courier/presentation/courier_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait for a focused field-agent experience.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.charcoal,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: KrisheMrvCourierApp(),
    ),
  );
}

class KrisheMrvCourierApp extends StatelessWidget {
  const KrisheMrvCourierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KriSHE MRV Courier',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.deepEarth,
      home: const CourierScreen(),
    );
  }
}
