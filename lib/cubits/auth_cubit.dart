import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../models/user.dart';
import '../models/transaction.dart';

/// Holds the authentication state of the application.
class AuthState {
  /// The currently logged-in user profile. Null if not authenticated.
  final User? user;
  
  /// Indicates if an authentication process (login/signup) is in progress.
  final bool isLoading;
  
  /// Holds an error message if an operation fails.
  final String? error;

  AuthState({this.user, this.isLoading = false, this.error});
}

/// Manages User Authentication and Profile data using Supabase.
class AuthCubit extends Cubit<AuthState> {
  final SupabaseClient _supabase = Supabase.instance.client;

  AuthCubit() : super(AuthState()) {
    _init();
  }

  /// Initializes the cubit by listening to Supabase auth state changes.
  /// 
  /// This ensures the app automatically reacts when a user signs in, signs out,
  /// or when a session is restored on app restart.
  void _init() {
    _supabase.auth.onAuthStateChange.listen((data) async {
      final Session? session = data.session;
      
      if (session != null) {
        // If a session exists but we haven't fetched the user profile yet,
        // we fetch it from the 'users' table.
        if (state.user == null) {
           _fetchAndEmitUser(session.user.id);
        }
      } else {
        // Clear user state if session is lost (logged out).
        emit(AuthState(user: null));
      }
    });
  }

  /// Fetches the user profile from the database and updates the state.
  Future<void> _fetchAndEmitUser(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('uid', userId)
          .maybeSingle();
          
      if (response != null) {
        emit(AuthState(user: User.fromJson(response)));
      } else {
        // Profile might not exist yet if the user just signed up
        // but the profile insertion is still in progress.
      }
    } catch (e) {
      emit(AuthState(error: e.toString()));
    }
  }

  /// Authenticates a user with email and password.
  /// 
  /// Returns `true` if successful, `false` otherwise.
  Future<bool> login(String email, String password) async {
    emit(AuthState(isLoading: true));
    try {
      final res = await _supabase.auth.signInWithPassword(email: email, password: password);
      if (res.user != null) {
        await _fetchAndEmitUser(res.user!.id);
      }
      return true;
    } catch (e) {
      emit(AuthState(error: e.toString()));
      return false;
    }
  }

  /// Registers a new user and creates their profile in the database.
  /// 
  /// This method performs multiple steps:
  /// 1. Signs up the user in Supabase Auth.
  /// 2. Creates a user profile record in the 'users' table.
  /// 3. Records an initial 'Monthly Income' transaction.
  Future<bool> signUp(String email, String password, String name, double monthlyIncome) async {
    emit(AuthState(isLoading: true));
    try {
      final res = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': name},
      );
      
      if (res.user == null) throw Exception('Sign up failed - no user returned');
      
      final uid = res.user!.id;
      // Set the next deposit date to 30 days from now.
      final nextDeposit = DateTime.now().add(const Duration(days: 30));

      final newUser = User(
        uid: uid,
        email: email,
        displayName: name,
        monthlyIncome: monthlyIncome,
        nextDepositDate: nextDeposit,
      );

      // Step 2: Create profile record.
      await _supabase.from('users').upsert(newUser.toMap());

      // Step 3: Create initial income transaction to reflect the starting balance.
      final initialTransaction = Transaction(
        title: 'Initial Monthly Income',
        category: 'salary',
        amount: monthlyIncome,
        date: DateTime.now(),
        isIncome: true,
        budgetType: 'income',
      );
      
      await _supabase.from('transactions').insert(
        initialTransaction.toMap()..['user_id'] = uid
      );
      // Update state with the new user profile.
      emit(AuthState(user: newUser));
      return true;
    } catch (e) {
      emit(AuthState(error: e.toString()));
      return false;
    }
  }

  /// Signs out the current user.
  Future<void> logout() async {
    await _supabase.auth.signOut();
    emit(AuthState(user: null));
  }
}
