import 'core/network/connection_gate.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'features/viewmodel/authen_viewmodel.dart';
import 'features/viewmodel/push_service.dart';
import 'features/viewmodel/user_manager_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/theme_viewmodel.dart';
import "core/theme/app_theme.dart";
import 'package:google_fonts/google_fonts.dart';
import 'package:newss/features/users/view/intro/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await dotenv.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthenViewModel()),
        ChangeNotifierProvider(create: (_) => UserManagerViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeVM = Provider.of<ThemeViewModel>(context);

    return MaterialApp(
      navigatorKey: PushService.instance.navigatorKey,
      scaffoldMessengerKey: PushService.instance.messengerKey,
      title: 'Newss',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(AppTheme.lightTheme.textTheme),
      ),

      darkTheme: AppTheme.darkTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(AppTheme.darkTheme.textTheme),
      ),
      themeMode: themeVM.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      builder: (context, child) => ConnectionGate(child: child!),
      home: const SplashScreen(),
    );
  }
}
