import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../models/transaction.dart';
import '../models/user.dart';

/// Holds the state of the budget and transactions.
class BudgetState {
  /// List of all transactions for the current user.
  final List<Transaction> transactions;
  
  /// Indicates if data is being fetched or updated.
  final bool isLoading;
  
  /// Holds an error message if an operation fails.
  final String? error;
  
  /// The user's monthly income, used as the base for budget calculations.
  final double monthlyIncome;
  
  /// Percentage of income allocated to 'Essentials' (e.g., 50%).
  final double essentials;
  
  /// Percentage of income allocated to 'Lifestyle' (e.g., 30%).
  final double lifestyle;
  
  /// Percentage of income allocated to 'Savings' (e.g., 20%).
  final double savings;

  BudgetState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
    this.essentials = 50.0,
    this.lifestyle = 30.0,
    this.savings = 20.0,
    this.monthlyIncome = 0.0,
  });

  /// Creates a copy of the current state with updated fields.
  BudgetState copyWith({
    List<Transaction>? transactions,
    bool? isLoading,
    String? error,
    double? essentials,
    double? lifestyle,
    double? savings,
    double? monthlyIncome,
  }) {
    return BudgetState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      essentials: essentials ?? this.essentials,
      lifestyle: lifestyle ?? this.lifestyle,
      savings: savings ?? this.savings,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
    );
  }
}

/// Manages the user's budget, transactions, and recurring income logic.
class BudgetCubit extends Cubit<BudgetState> {
  final SupabaseClient _supabase = Supabase.instance.client;
  User? _currentUser;
  StreamSubscription? _transactionSubscription;

  BudgetCubit() : super(BudgetState());

  /// Updates the current user context for the cubit.
  /// 
  /// When the user changes (e.g., login/logout), it cancels previous subscriptions
  /// and starts tracking transactions for the new user.
  void updateUser(User? user) {
    if (_currentUser?.uid != user?.uid) {
      _currentUser = user;
      _transactionSubscription?.cancel();
      
      if (_currentUser != null) {
        emit(state.copyWith(monthlyIncome: _currentUser!.monthlyIncome));
        _subscribeToTransactions();
        checkRecurringIncome();
      } else {
        emit(state.copyWith(transactions: [], monthlyIncome: 0.0));
      }
    }
  }

  /// Sets up a real-time stream to listen for transaction changes in the database.
  void _subscribeToTransactions() {
    if (_currentUser == null) return;
    
    emit(state.copyWith(isLoading: true));
    
    // Initial manual fetch to ensure data is displayed immediately while the stream connects.
    _fetchTransactions();

    _transactionSubscription = _supabase
        .from('transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', _currentUser!.uid)
        .order('date', ascending: false)
        .listen((data) {
      final transactions = data.map((json) => Transaction.fromJson(json)).toList();
      emit(state.copyWith(transactions: transactions, isLoading: false));
    }, onError: (e) {
      emit(state.copyWith(error: e.toString(), isLoading: false));
    });
  }

  /// Manually fetches all transactions for the current user.
  Future<void> _fetchTransactions() async {
    if (_currentUser == null) return;
    try {
      final data = await _supabase
          .from('transactions')
          .select()
          .eq('user_id', _currentUser!.uid)
          .order('date', ascending: false);
      
      final transactions = (data as List).map((json) => Transaction.fromJson(json)).toList();
      emit(state.copyWith(transactions: transactions, isLoading: false));
    } catch (e) {
      print('Error fetching transactions: $e');
    }
  }

  /// Adds a new transaction to the database.
  Future<void> addTransaction(Transaction tx) async {
    if (_currentUser == null) return;
    try {
      await _supabase.from('transactions').insert(
        tx.toMap()..['user_id'] = _currentUser!.uid
      );
      // Manually fetch after insert to ensure the UI is in sync.
      await _fetchTransactions();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// Deletes a transaction from the database.
  Future<void> removeTransaction(String? txId) async {
    if (_currentUser == null || txId == null) return;
    try {
      await _supabase.from('transactions').delete().eq('id', txId);
      await _fetchTransactions();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// Checks if it's time to add a recurring monthly income transaction.
  /// 
  /// If the current date is past the `nextDepositDate` stored in the user profile,
  /// it adds a 'Monthly Salary' transaction and rolls the next deposit date forward by 30 days.
  Future<void> checkRecurringIncome() async {
    if (_currentUser == null) return;

    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('uid', _currentUser!.uid)
          .maybeSingle();
      
      if (response == null) return;
      
      final userData = User.fromJson(response);
      
      if (DateTime.now().isAfter(userData.nextDepositDate)) {
        final newTx = Transaction(
          title: 'Monthly Salary',
          category: 'salary',
          amount: userData.monthlyIncome,
          date: DateTime.now(),
          isIncome: true,
          budgetType: 'income',
        );

        await addTransaction(newTx);
        
        // Update the next deposit date in the database.
        final newNextDate = userData.nextDepositDate.add(const Duration(days: 30));
        await _supabase
            .from('users')
            .update({'nextDepositDate': newNextDate.toIso8601String()})
            .eq('uid', _currentUser!.uid);
      }
    } catch (e) {
      print('Error checking recurring income: $e');
    }
  }

  /// Calculates the current net balance (Total Income - Total Expenses).
  double get currentBalance {
    double balance = 0;
    for (var tx in state.transactions) {
      if (tx.isIncome) {
        balance += tx.amount;
      } else {
        balance -= tx.amount;
      }
    }
    return balance;
  }

  /// Updates the 50/30/20 budget percentages.
  void updateStrategy({required double essentials, required double lifestyle, required double savings}) {
    emit(state.copyWith(essentials: essentials, lifestyle: lifestyle, savings: savings));
  }

  /// Returns the total sum of all income transactions.
  double get totalIncome => state.transactions
      .where((tx) => tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Maximum amount available for Essentials based on percentage.
  double get essentialLimit => state.monthlyIncome * (state.essentials / 100);
  
  /// Maximum amount available for Lifestyle based on percentage.
  double get lifestyleLimit => state.monthlyIncome * (state.lifestyle / 100);

  /// Sum of all expenses categorized as 'essential'.
  double get spentEssentials => state.transactions
      .where((tx) => !tx.isIncome && tx.budgetType == 'essential')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Sum of all expenses categorized as 'lifestyle'.
  double get spentLifestyle => state.transactions
      .where((tx) => !tx.isIncome && tx.budgetType == 'lifestyle')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  /// Remaining budget for Essentials.
  double get remainingEssentials => essentialLimit - spentEssentials;
  
  /// Remaining budget for Lifestyle.
  double get remainingLifestyle => lifestyleLimit - spentLifestyle;

  @override
  Future<void> close() {
    _transactionSubscription?.cancel();
    return super.close();
  }
}

