import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact_model.dart';
import '../models/wallet_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/debt_model.dart';
import '../models/savings_goal_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_money.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Contacts table
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        photo TEXT
      )
    ''');

    // 2. Wallets table
    await db.execute('''
      CREATE TABLE wallets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL,
        color_value INTEGER NOT NULL,
        icon_name TEXT NOT NULL,
        account_number TEXT
      )
    ''');

    // 3. Categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_name TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 4. Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        wallet_id INTEGER NOT NULL,
        to_wallet_id INTEGER,
        category_id INTEGER,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        photo_path TEXT,
        latitude REAL,
        longitude REAL,
        location_name TEXT,
        FOREIGN KEY (wallet_id) REFERENCES wallets (id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL
      )
    ''');

    // 5. Budgets table
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        amount_limit REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // 6. Debts / Loans table (linked with contacts)
    await db.execute('''
      CREATE TABLE debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contact_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        due_date TEXT,
        is_paid INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (contact_id) REFERENCES contacts (id) ON DELETE CASCADE
      )
    ''');

    // 7. Savings Goals table
    await db.execute('''
      CREATE TABLE savings_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0,
        deadline TEXT,
        icon_name TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _seedDefaults(db);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS wallets (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          balance REAL NOT NULL,
          color_value INTEGER NOT NULL,
          icon_name TEXT NOT NULL,
          account_number TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          icon_name TEXT NOT NULL,
          color_value INTEGER NOT NULL,
          is_default INTEGER NOT NULL DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          wallet_id INTEGER NOT NULL,
          to_wallet_id INTEGER,
          category_id INTEGER,
          type TEXT NOT NULL,
          amount REAL NOT NULL,
          date TEXT NOT NULL,
          note TEXT,
          photo_path TEXT,
          latitude REAL,
          longitude REAL,
          location_name TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS budgets (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          category_id INTEGER NOT NULL,
          amount_limit REAL NOT NULL,
          month INTEGER NOT NULL,
          year INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS debts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          contact_id INTEGER NOT NULL,
          type TEXT NOT NULL,
          amount REAL NOT NULL,
          due_date TEXT,
          is_paid INTEGER NOT NULL DEFAULT 0,
          note TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS savings_goals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          target_amount REAL NOT NULL,
          current_amount REAL NOT NULL DEFAULT 0,
          deadline TEXT,
          icon_name TEXT NOT NULL,
          color_value INTEGER NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0
        )
      ''');

      await _seedDefaults(db);
    }
  }

  Future<void> _seedDefaults(Database db) async {
    // Seed default wallets
    final walletCashId = await db.insert('wallets', {
      'name': 'Dompet Tunai (Cash)',
      'type': 'cash',
      'balance': 750000.0,
      'color_value': 0xFF7C5FC9,
      'icon_name': 'account_balance_wallet',
      'account_number': null,
    });

    final walletBankId = await db.insert('wallets', {
      'name': 'Rekening BCA',
      'type': 'bank',
      'balance': 5400000.0,
      'color_value': 0xFF1976D2,
      'icon_name': 'account_balance',
      'account_number': '8830129841',
    });

    final walletEwalletId = await db.insert('wallets', {
      'name': 'GoPay / OVO',
      'type': 'ewallet',
      'balance': 350000.0,
      'color_value': 0xFF00897B,
      'icon_name': 'phone_android',
      'account_number': '08123456789',
    });

    // Seed default expense categories
    final catFood = await db.insert('categories', {
      'name': 'Makanan & Minuman',
      'type': 'expense',
      'icon_name': 'restaurant',
      'color_value': 0xFFE53935,
      'is_default': 1,
    });

    final catTransport = await db.insert('categories', {
      'name': 'Transportasi & Bensin',
      'type': 'expense',
      'icon_name': 'directions_car',
      'color_value': 0xFFFB8C00,
      'is_default': 1,
    });

    final catShopping = await db.insert('categories', {
      'name': 'Belanja & Kebutuhan',
      'type': 'expense',
      'icon_name': 'shopping_cart',
      'color_value': 0xFF43A047,
      'is_default': 1,
    });

    final catBills = await db.insert('categories', {
      'name': 'Tagihan & Utilitas',
      'type': 'expense',
      'icon_name': 'receipt_long',
      'color_value': 0xFF1976D2,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Hiburan & Hobi',
      'type': 'expense',
      'icon_name': 'sports_esports',
      'color_value': 0xFF8E24AA,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Kesehatan',
      'type': 'expense',
      'icon_name': 'medical_services',
      'color_value': 0xFFD81B60,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Pendidikan & Kursus',
      'type': 'expense',
      'icon_name': 'school',
      'color_value': 0xFF00ACC1,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Lain-lain',
      'type': 'expense',
      'icon_name': 'category',
      'color_value': 0xFF546E7A,
      'is_default': 1,
    });

    // Seed default income categories
    final catSalary = await db.insert('categories', {
      'name': 'Gaji Pokok',
      'type': 'income',
      'icon_name': 'payments',
      'color_value': 0xFF43A047,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Bonus & Tunjangan',
      'type': 'income',
      'icon_name': 'monetization_on',
      'color_value': 0xFF00897B,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Investasi & Dividen',
      'type': 'income',
      'icon_name': 'trending_up',
      'color_value': 0xFF1976D2,
      'is_default': 1,
    });

    await db.insert('categories', {
      'name': 'Bisnis Sampingan',
      'type': 'income',
      'icon_name': 'work',
      'color_value': 0xFFFB8C00,
      'is_default': 1,
    });

    // Seed initial sample transactions
    final now = DateTime.now();
    await db.insert('transactions', {
      'wallet_id': walletBankId,
      'category_id': catSalary,
      'type': 'income',
      'amount': 6500000.0,
      'date': now.subtract(const Duration(days: 3)).toIso8601String(),
      'note': 'Gaji Bulanan',
      'location_name': 'Kantor',
    });

    await db.insert('transactions', {
      'wallet_id': walletCashId,
      'category_id': catFood,
      'type': 'expense',
      'amount': 45000.0,
      'date': now.subtract(const Duration(hours: 4)).toIso8601String(),
      'note': 'Makan siang resto',
      'latitude': -8.5650,
      'longitude': 115.0870,
      'location_name': 'Warung Makan Sejahtera',
    });

    await db.insert('transactions', {
      'wallet_id': walletEwalletId,
      'category_id': catTransport,
      'type': 'expense',
      'amount': 30000.0,
      'date': now.subtract(const Duration(days: 1)).toIso8601String(),
      'note': 'Ojek online & bensin',
      'location_name': 'SPBU Pertamina',
    });

    await db.insert('transactions', {
      'wallet_id': walletBankId,
      'category_id': catBills,
      'type': 'expense',
      'amount': 350000.0,
      'date': now.subtract(const Duration(days: 2)).toIso8601String(),
      'note': 'Tagihan Internet & Listrik',
      'location_name': 'Online Banking',
    });

    // Seed sample budget for this month
    await db.insert('budgets', {
      'category_id': catFood,
      'amount_limit': 1500000.0,
      'month': now.month,
      'year': now.year,
    });

    await db.insert('budgets', {
      'category_id': catTransport,
      'amount_limit': 600000.0,
      'month': now.month,
      'year': now.year,
    });

    await db.insert('budgets', {
      'category_id': catShopping,
      'amount_limit': 1000000.0,
      'month': now.month,
      'year': now.year,
    });

    // Seed sample savings goals
    await db.insert('savings_goals', {
      'title': 'Dana Darurat (6 Bulan)',
      'target_amount': 18000000.0,
      'current_amount': 6500000.0,
      'deadline': now.add(const Duration(days: 180)).toIso8601String(),
      'icon_name': 'savings',
      'color_value': 0xFF00897B,
      'is_completed': 0,
    });

    await db.insert('savings_goals', {
      'title': 'Liburan Akhir Tahun',
      'target_amount': 5000000.0,
      'current_amount': 2250000.0,
      'deadline': DateTime(now.year, 12, 25).toIso8601String(),
      'icon_name': 'flight',
      'color_value': 0xFF7C5FC9,
      'is_completed': 0,
    });
  }

  // ==========================================
  // CONTACTS CRUD
  // ==========================================
  Future<int> insertContact(Contact contact) async {
    final db = await database;
    return await db.insert('contacts', contact.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Contact>> getAllContacts() async {
    final db = await database;
    final result = await db.query('contacts', orderBy: 'name ASC');
    return result.map((map) => Contact.fromMap(map)).toList();
  }

  Future<Contact?> getContact(int id) async {
    final db = await database;
    final result = await db.query('contacts', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Contact.fromMap(result.first);
    return null;
  }

  Future<int> updateContact(Contact contact) async {
    final db = await database;
    return await db.update('contacts', contact.toMap(), where: 'id = ?', whereArgs: [contact.id]);
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Contact>> searchContacts(String query) async {
    final db = await database;
    final result = await db.query(
      'contacts',
      where: 'name LIKE ? OR phone LIKE ? OR email LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((map) => Contact.fromMap(map)).toList();
  }

  // ==========================================
  // WALLETS CRUD
  // ==========================================
  Future<int> insertWallet(Wallet wallet) async {
    final db = await database;
    return await db.insert('wallets', wallet.toMap());
  }

  Future<List<Wallet>> getAllWallets() async {
    final db = await database;
    final result = await db.query('wallets', orderBy: 'id ASC');
    return result.map((map) => Wallet.fromMap(map)).toList();
  }

  Future<Wallet?> getWallet(int id) async {
    final db = await database;
    final result = await db.query('wallets', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Wallet.fromMap(result.first);
    return null;
  }

  Future<int> updateWallet(Wallet wallet) async {
    final db = await database;
    return await db.update('wallets', wallet.toMap(), where: 'id = ?', whereArgs: [wallet.id]);
  }

  Future<int> deleteWallet(int id) async {
    final db = await database;
    return await db.delete('wallets', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> adjustWalletBalance(int walletId, double deltaAmount) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE wallets SET balance = balance + ? WHERE id = ?',
      [deltaAmount, walletId],
    );
  }

  // ==========================================
  // CATEGORIES CRUD
  // ==========================================
  Future<int> insertCategory(Category category) async {
    final db = await database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<Category>> getCategories({String? type}) async {
    final db = await database;
    final List<Map<String, dynamic>> result;
    if (type != null) {
      result = await db.query('categories', where: 'type = ?', whereArgs: [type], orderBy: 'name ASC');
    } else {
      result = await db.query('categories', orderBy: 'type DESC, name ASC');
    }
    return result.map((map) => Category.fromMap(map)).toList();
  }

  Future<int> updateCategory(Category category) async {
    final db = await database;
    return await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // TRANSACTIONS CRUD & QUERIES
  // ==========================================
  Future<int> insertTransaction(TransactionModel tx) async {
    final db = await database;
    final id = await db.insert('transactions', tx.toMap());

    // Update wallet balance automatically
    if (tx.type == 'expense') {
      await adjustWalletBalance(tx.walletId, -tx.amount);
    } else if (tx.type == 'income') {
      await adjustWalletBalance(tx.walletId, tx.amount);
    } else if (tx.type == 'transfer' && tx.toWalletId != null) {
      await adjustWalletBalance(tx.walletId, -tx.amount);
      await adjustWalletBalance(tx.toWalletId!, tx.amount);
    }

    return id;
  }

  Future<List<TransactionModel>> getAllTransactions({
    int? limit,
    String? type,
    int? walletId,
    int? categoryId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String query = '''
      SELECT 
        t.*, 
        w.name AS wallet_name, 
        w2.name AS to_wallet_name,
        c.name AS category_name, 
        c.icon_name AS category_icon, 
        c.color_value AS category_color
      FROM transactions t
      LEFT JOIN wallets w ON t.wallet_id = w.id
      LEFT JOIN wallets w2 ON t.to_wallet_id = w2.id
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE 1=1
    ''';

    List<dynamic> args = [];
    if (type != null) {
      query += ' AND t.type = ?';
      args.add(type);
    }
    if (walletId != null) {
      query += ' AND (t.wallet_id = ? OR t.to_wallet_id = ?)';
      args.add(walletId);
      args.add(walletId);
    }
    if (categoryId != null) {
      query += ' AND t.category_id = ?';
      args.add(categoryId);
    }
    if (startDate != null) {
      query += ' AND t.date >= ?';
      args.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      query += ' AND t.date <= ?';
      args.add(endDate.toIso8601String());
    }

    query += ' ORDER BY t.date DESC';
    if (limit != null) {
      query += ' LIMIT $limit';
    }

    final result = await db.rawQuery(query, args);
    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<int> deleteTransaction(TransactionModel tx) async {
    final db = await database;
    // Revert wallet balance changes
    if (tx.type == 'expense') {
      await adjustWalletBalance(tx.walletId, tx.amount);
    } else if (tx.type == 'income') {
      await adjustWalletBalance(tx.walletId, -tx.amount);
    } else if (tx.type == 'transfer' && tx.toWalletId != null) {
      await adjustWalletBalance(tx.walletId, tx.amount);
      await adjustWalletBalance(tx.toWalletId!, -tx.amount);
    }

    return await db.delete('transactions', where: 'id = ?', whereArgs: [tx.id]);
  }

  // Monthly summary for income and expense
  Future<Map<String, double>> getMonthlySummary(int month, int year) async {
    final db = await database;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();

    final result = await db.rawQuery('''
      SELECT 
        type, 
        SUM(amount) as total 
      FROM transactions 
      WHERE date >= ? AND date <= ? 
      GROUP BY type
    ''', [start, end]);

    double income = 0.0;
    double expense = 0.0;

    for (final row in result) {
      final type = row['type'] as String;
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      if (type == 'income') {
        income = total;
      } else if (type == 'expense') {
        expense = total;
      }
    }

    return {
      'income': income,
      'expense': expense,
      'net': income - expense,
    };
  }

  // Category spending breakdown for Pie Chart
  Future<List<Map<String, dynamic>>> getCategorySpending(int month, int year) async {
    final db = await database;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();

    final result = await db.rawQuery('''
      SELECT 
        c.id, 
        c.name, 
        c.icon_name, 
        c.color_value, 
        SUM(t.amount) as total_amount
      FROM transactions t
      JOIN categories c ON t.category_id = c.id
      WHERE t.type = 'expense' AND t.date >= ? AND t.date <= ?
      GROUP BY c.id
      ORDER BY total_amount DESC
    ''', [start, end]);

    return result;
  }

  // ==========================================
  // BUDGETS CRUD
  // ==========================================
  Future<int> insertOrUpdateBudget(Budget budget) async {
    final db = await database;
    final existing = await db.query(
      'budgets',
      where: 'category_id = ? AND month = ? AND year = ?',
      whereArgs: [budget.categoryId, budget.month, budget.year],
    );

    if (existing.isNotEmpty) {
      return await db.update(
        'budgets',
        budget.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      return await db.insert('budgets', budget.toMap());
    }
  }

  Future<List<Budget>> getBudgets(int month, int year) async {
    final db = await database;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();

    final result = await db.rawQuery('''
      SELECT 
        b.*, 
        c.name AS category_name, 
        c.icon_name AS category_icon, 
        c.color_value AS category_color,
        IFNULL((
          SELECT SUM(amount) FROM transactions 
          WHERE category_id = b.category_id 
            AND type = 'expense' 
            AND date >= ? AND date <= ?
        ), 0.0) AS spent_amount
      FROM budgets b
      JOIN categories c ON b.category_id = c.id
      WHERE b.month = ? AND b.year = ?
      ORDER BY b.amount_limit DESC
    ''', [start, end, month, year]);

    return result.map((map) => Budget.fromMap(
      map,
      spentAmount: (map['spent_amount'] as num).toDouble(),
    )).toList();
  }

  Future<int> deleteBudget(int id) async {
    final db = await database;
    return await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // DEBTS & LOANS CRUD (UTANG-PIUTANG)
  // ==========================================
  Future<int> insertDebt(DebtModel debt) async {
    final db = await database;
    return await db.insert('debts', debt.toMap());
  }

  Future<List<DebtModel>> getAllDebts({String? type, bool? isPaid}) async {
    final db = await database;
    String query = '''
      SELECT 
        d.*, 
        c.name AS contact_name, 
        c.phone AS contact_phone, 
        c.photo AS contact_photo
      FROM debts d
      JOIN contacts c ON d.contact_id = c.id
      WHERE 1=1
    ''';

    List<dynamic> args = [];
    if (type != null) {
      query += ' AND d.type = ?';
      args.add(type);
    }
    if (isPaid != null) {
      query += ' AND d.is_paid = ?';
      args.add(isPaid ? 1 : 0);
    }

    query += ' ORDER BY d.is_paid ASC, d.due_date ASC, d.created_at DESC';
    final result = await db.rawQuery(query, args);
    return result.map((map) => DebtModel.fromMap(map)).toList();
  }

  Future<int> updateDebt(DebtModel debt) async {
    final db = await database;
    return await db.update('debts', debt.toMap(), where: 'id = ?', whereArgs: [debt.id]);
  }

  Future<int> toggleDebtPaid(int debtId, bool isPaid) async {
    final db = await database;
    return await db.update(
      'debts',
      {'is_paid': isPaid ? 1 : 0},
      where: 'id = ?',
      whereArgs: [debtId],
    );
  }

  Future<int> deleteDebt(int id) async {
    final db = await database;
    return await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }

  // ==========================================
  // SAVINGS GOALS CRUD
  // ==========================================
  Future<int> insertSavingsGoal(SavingsGoal goal) async {
    final db = await database;
    return await db.insert('savings_goals', goal.toMap());
  }

  Future<List<SavingsGoal>> getAllSavingsGoals() async {
    final db = await database;
    final result = await db.query('savings_goals', orderBy: 'is_completed ASC, deadline ASC');
    return result.map((map) => SavingsGoal.fromMap(map)).toList();
  }

  Future<int> updateSavingsGoal(SavingsGoal goal) async {
    final db = await database;
    return await db.update('savings_goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<void> contributeToSavingsGoal(int goalId, double amount, int walletId) async {
    final db = await database;
    // Deduct from wallet
    await adjustWalletBalance(walletId, -amount);
    // Add to goal
    await db.rawUpdate(
      'UPDATE savings_goals SET current_amount = current_amount + ?, is_completed = CASE WHEN current_amount + ? >= target_amount THEN 1 ELSE 0 END WHERE id = ?',
      [amount, amount, goalId],
    );
  }

  Future<int> deleteSavingsGoal(int id) async {
    final db = await database;
    return await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}