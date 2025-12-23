// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/budget_cubit.dart';
import 'cubits/settings_cubit.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'utils/theme.dart';
import 'utils/app_localizations.dart';

import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

/// Main entry point of the Tahweesha app.
/// 
/// This file initializes the Flutter environment, configures Supabase,
/// sets up global state providers (BLoC), and defines the root application widget.
void main() async {
  // Ensure Flutter engine is ready before calling asynchronous native plugins.
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase with project credentials.
  // Note: For production apps, these should ideally be stored in environment variables.
  await Supabase.initialize(
    url: 'https://emsmvlzqhvbmyektglfs.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVtc212bHpxaHZibXlla3RnbGZzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1MDcxMTcsImV4cCI6MjA4MjA4MzExN30.2NDX8gHHex2mUlS4iDgV-5YwpVehUUMR8NrXsQok0ig',
  );

  runApp(
    // MultiBlocProvider injects state management logic at the root, 
    // making these cubits accessible throughout the entire app.
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => BudgetCubit()),
        BlocProvider(create: (_) => SettingsCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

/// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listens for changes in Settings (like language/dark mode) and rebuilds the app.
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        return MaterialApp(
          title: 'Tahweesha',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          
          // Localization settings for multi-language support.
          locale: settingsState.locale,
          supportedLocales: const [
            Locale('en', ''), // English
            Locale('ar', ''), // Arabic
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          
          // Initial screen shown while the app resolves the auth state.
          home: const SplashScreen(),
          
          // Named routes for easier navigation.
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignupScreen(),
            '/home': (context) => const AuthWrapper(),
          },
        );
      },
    );
  }
}

/// A wrapper widget that determines which screen to show based on the user's login status.
/// 
/// It also acts as a bridge between [AuthCubit] and [BudgetCubit] to ensure 
/// that transaction data is loaded for the correct user.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      // Listens for auth state changes to update the BudgetCubit context.
      listener: (context, state) {
        context.read<BudgetCubit>().updateUser(state.user);
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          // If a user profile is present, show the Home dashboard.
          if (state.user != null) {
            return const HomeScreen();
          }
          // Otherwise, redirect to the Login screen.
          return const LoginScreen();
        },
      ),
    );
  }
}