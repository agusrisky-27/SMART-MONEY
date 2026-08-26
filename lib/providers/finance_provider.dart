import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/wallet_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/debt_model.dart';
import '../models/savings_goal_model.dart';
import '../models/contact_model.dart';

class FinanceProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // Wallets
  List<Wallet> _wallets = [];
  List<Wallet> get wallets => _wallets;
  double get totalBalance => _wallets.fold(0.0, (sum, w) => sum + w.balance);

  // Categories
  List<Category> _expenseCategories = [];
  List<Category> get expenseCategories => _expenseCategories;

  List<Category> _incomeCategories = [];
  List<Category> get incomeCategories => _incomeCategories;

  // Transactions
  List<TransactionModel> _recentTransactions = [];
  List<TransactionModel> get recentTransactions => _recentTransactions;

  List<TransactionModel> _allTransactions = [];
  List<TransactionModel> get allTransactions => _allTransactions;

  // Summary Metrics (Current Month)
  int _selectedMonth = DateTime.now().month;
  int get selectedMonth => _selectedMonth;

  int _selectedYear = DateTime.now().year;
  int get selectedYear => _selectedYear;

  double _monthlyIncome = 0.0;
  double get monthlyIncome => _monthlyIncome;

  double _monthlyExpense = 0.0;
  double get monthlyExpense => _monthlyExpense;

  double get netCashFlow => _monthlyIncome - _monthlyExpense;

  List<Map<String, dynamic>> _categorySpending = [];
  List<Map<String, dynamic>> get categorySpending => _categorySpending;

  // Budgets
  List<Budget> _budgets = [];
  List<Budget> get budgets => _budgets;

  // Debts
  List<DebtModel> _debts = [];
  List<DebtModel> get debts => _debts;
  double get totalReceivable => _debts.where((d) => d.type == 'receivable' && !d.isPaid).fold(0.0, (sum, d) => sum + d.amount);
  double get totalPayable => _debts.where((d) => d.type == 'payable' && !d.isPaid).fold(0.0, (sum, d) => sum + d.amount);

  // Savings Goals
  List<SavingsGoal> _savingsGoals = [];
  List<SavingsGoal> get savingsGoals => _savingsGoals;

  // Contacts
  List<Contact> _contacts = [];
  List<Contact> get contacts => _contacts;

  FinanceProvider() {
    loadAllData();
  }

  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        _loadWallets(),
        _loadCategories(),
        _loadTransactions(),
        _loadMonthlySummary(),
        _loadCategorySpending(),
        _loadBudgets(),
        _loadDebts(),
        _loadSavingsGoals(),
        _loadContacts(),
      ]);
    } catch (e) {
      debugPrint('Error loading finance data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedMonthYear(int month, int year) async {
    _selectedMonth = month;
    _selectedYear = year;
    await Future.wait([
      _loadMonthlySummary(),
      _loadCategorySpending(),
      _loadBudgets(),
    ]);
    notifyListeners();
  }

  Future<void> _loadWallets() async {
    _wallets = await _db.getAllWallets();
  }

  Future<void> _loadCategories() async {
    _expenseCategories = await _db.getCategories(type: 'expense');
    _incomeCategories = await _db.getCategories(type: 'income');
  }

  Future<void> _loadTransactions() async {
    _recentTransactions = await _db.getAllTransactions(limit: 10);
    _allTransactions = await _db.getAllTransactions();
  }

  Future<void> _loadMonthlySummary() async {
    final summary = await _db.getMonthlySummary(_selectedMonth, _selectedYear);
    _monthlyIncome = summary['income'] ?? 0.0;
    _monthlyExpense = summary['expense'] ?? 0.0;
  }

  Future<void> _loadCategorySpending() async {
    _categorySpending = await _db.getCategorySpending(_selectedMonth, _selectedYear);
  }

  Future<void> _loadBudgets() async {
    _budgets = await _db.getBudgets(_selectedMonth, _selectedYear);
  }

  Future<void> _loadDebts() async {
    _debts = await _db.getAllDebts();
  }

  Future<void> _loadSavingsGoals() async {
    _savingsGoals = await _db.getAllSavingsGoals();
  }

  Future<void> _loadContacts() async {
    _contacts = await _db.getAllContacts();
  }

  // ----------------------------------------------------
  // TRANSACTIONS ACTIONS
  // ----------------------------------------------------
  Future<void> addTransaction(TransactionModel tx) async {
    await _db.insertTransaction(tx);
    await loadAllData();
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    await _db.deleteTransaction(tx);
    await loadAllData();
  }

  // ----------------------------------------------------
  // WALLETS ACTIONS
  // ----------------------------------------------------
  Future<void> addWallet(Wallet wallet) async {
    await _db.insertWallet(wallet);
    await _loadWallets();
    notifyListeners();
  }

  Future<void> updateWallet(Wallet wallet) async {
    await _db.updateWallet(wallet);
    await _loadWallets();
    notifyListeners();
  }

  Future<void> deleteWallet(int walletId) async {
    await _db.deleteWallet(walletId);
    await loadAllData();
  }

  // ----------------------------------------------------
  // BUDGET ACTIONS
  // ----------------------------------------------------
  Future<void> setBudget(Budget budget) async {
    await _db.insertOrUpdateBudget(budget);
    await _loadBudgets();
    notifyListeners();
  }

  Future<void> deleteBudget(int id) async {
    await _db.deleteBudget(id);
    await _loadBudgets();
    notifyListeners();
  }

  // ----------------------------------------------------
  // DEBTS ACTIONS
  // ----------------------------------------------------
  Future<void> addDebt(DebtModel debt) async {
    await _db.insertDebt(debt);
    await _loadDebts();
    notifyListeners();
  }

  Future<void> toggleDebtPaid(int debtId, bool isPaid) async {
    await _db.toggleDebtPaid(debtId, isPaid);
    await _loadDebts();
    notifyListeners();
  }

  Future<void> deleteDebt(int id) async {
    await _db.deleteDebt(id);
    await _loadDebts();
    notifyListeners();
  }

  // ----------------------------------------------------
  // SAVINGS GOALS ACTIONS
  // ----------------------------------------------------
  Future<void> addSavingsGoal(SavingsGoal goal) async {
    await _db.insertSavingsGoal(goal);
    await _loadSavingsGoals();
    notifyListeners();
  }

  Future<void> contributeToGoal(int goalId, double amount, int walletId) async {
    await _db.contributeToSavingsGoal(goalId, amount, walletId);
    await _loadWallets();
    await _loadSavingsGoals();
    notifyListeners();
  }

  Future<void> deleteSavingsGoal(int id) async {
    await _db.deleteSavingsGoal(id);
    await _loadSavingsGoals();
    notifyListeners();
  }

  // ----------------------------------------------------
  // CONTACTS ACTIONS
  // ----------------------------------------------------
  Future<void> refreshContacts() async {
    await _loadContacts();
    notifyListeners();
  }
}
