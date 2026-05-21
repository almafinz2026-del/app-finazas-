import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('survival.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return await openDatabase(
        filePath,
        version: 27,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }

    final dbDir = await getApplicationDocumentsDirectory();
    final path = join(dbDir.path, filePath);

    return await openDatabase(
      path,
      version: 27,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE life_events (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          type INTEGER NOT NULL,
          date TEXT NOT NULL,
          budget REAL NOT NULL,
          isCompleted INTEGER NOT NULL
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE budgets (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          emoji TEXT NOT NULL,
          amount REAL NOT NULL,
          recurrenceDay INTEGER NOT NULL,
          isCalendarLinked INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE subscriptions (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          billingDay INTEGER NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE behavior_events (
          id TEXT PRIMARY KEY,
          type INTEGER NOT NULL,
          category TEXT NOT NULL,
          amount REAL NOT NULL,
          timestamp TEXT NOT NULL,
          context TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute('ALTER TABLE debts ADD COLUMN priority INTEGER DEFAULT 2');
      await db.execute('ALTER TABLE savings_goals ADD COLUMN priority INTEGER DEFAULT 2');
      await db.execute('ALTER TABLE budgets ADD COLUMN priority INTEGER DEFAULT 2');
      await db.execute('ALTER TABLE subscriptions ADD COLUMN priority INTEGER DEFAULT 2');
    }
    if (oldVersion < 7) {
      // ✅ FIXED: Agregar columna isActive que faltaba en subscriptions
      try {
        await db.execute('ALTER TABLE subscriptions ADD COLUMN isActive INTEGER NOT NULL DEFAULT 1');
      } catch (_) { /* columna ya existe */ }
    }
    if (oldVersion < 8) {
      await db.execute('ALTER TABLE transactions ADD COLUMN invoiceId TEXT');
      await db.execute('''
        CREATE TABLE invoices (
          id TEXT PRIMARY KEY,
          imagePath TEXT NOT NULL,
          vendorName TEXT,
          date TEXT,
          totalAmount REAL,
          rawText TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE transaction_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          transactionId TEXT NOT NULL,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          quantity REAL NOT NULL DEFAULT 1.0,
          category TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE transaction_tags (
          transactionId TEXT NOT NULL,
          tag TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 9) {
      await db.execute('CREATE INDEX idx_transactions_date ON transactions(date DESC)');
      await db.execute('CREATE INDEX idx_transaction_items_txid ON transaction_items(transactionId)');
      await db.execute('CREATE INDEX idx_transaction_tags_txid ON transaction_tags(transactionId)');
      await db.execute('CREATE INDEX idx_behavior_events_ts ON behavior_events(timestamp DESC)');
    }
    if (oldVersion < 10) {
      try {
        await db.execute('ALTER TABLE life_events ADD COLUMN savedAmount REAL NOT NULL DEFAULT 0.0');
        await db.execute('ALTER TABLE life_events ADD COLUMN isReserved INTEGER NOT NULL DEFAULT 0');
      } catch (_) { /* ya existen */ }
    }
    if (oldVersion < 11) {
      await db.execute('''
        CREATE TABLE internal_allocations (
          id TEXT PRIMARY KEY,
          entityId TEXT NOT NULL,
          entityType TEXT NOT NULL,
          amount REAL NOT NULL,
          date TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 12) {
      try {
        await db.execute('ALTER TABLE subscriptions ADD COLUMN nextPaymentDate TEXT');
      } catch (_) { /* columna ya existe */ }
    }
    if (oldVersion < 13) {
      try {
        await db.execute('ALTER TABLE budgets ADD COLUMN nextResetDate TEXT');
      } catch (_) { /* columna ya existe */ }
    }
    if (oldVersion < 14) {
      try {
        await db.execute('ALTER TABLE transactions ADD COLUMN linkedBudgetTitle TEXT');
      } catch (_) { /* columna ya existe */ }
    }
    // v15: garantiza linkedBudgetTitle incluso en instalaciones frescas v14 donde _createDB lo omitía
    if (oldVersion < 15) {
      try {
        await db.execute('ALTER TABLE transactions ADD COLUMN linkedBudgetTitle TEXT');
      } catch (_) { /* columna ya existe — ok */ }
    }
    if (oldVersion < 16) {
      try {
        await db.execute('ALTER TABLE debts ADD COLUMN interestRate REAL DEFAULT 0.0');
        await db.execute('ALTER TABLE savings_goals ADD COLUMN urgencyRank INTEGER DEFAULT 2');
        await db.execute('ALTER TABLE life_events ADD COLUMN priority INTEGER DEFAULT 2');
      } catch (_) { /* handle duplicates */ }
    }
    if (oldVersion < 17) {
      try {
        // Ejecución robusta por si quedaron omitidas en la v16 para instalaciones previas
        await db.execute('ALTER TABLE debts ADD COLUMN interestRate REAL DEFAULT 0.0');
        await db.execute('ALTER TABLE savings_goals ADD COLUMN urgencyRank INTEGER DEFAULT 2');
        await db.execute('ALTER TABLE life_events ADD COLUMN priority INTEGER DEFAULT 2');
      } catch (_) { /* handle duplicates safely */ }
    }
    if (oldVersion < 18) {
      try {
        await db.execute('''
          CREATE TABLE accounts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            balance REAL NOT NULL,
            icon TEXT NOT NULL,
            creditLimit REAL,
            accountNumber TEXT,
            bankName TEXT
          )
        ''');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE transactions ADD COLUMN accountId TEXT');
      } catch (_) {}
    }
    if (oldVersion < 19) {
      try {
        await db.execute('ALTER TABLE accounts ADD COLUMN cutOffDay INTEGER');
        await db.execute('ALTER TABLE accounts ADD COLUMN paymentDueDay INTEGER');
      } catch (_) {}
    }
    if (oldVersion < 20) {
      try {
        await db.execute('ALTER TABLE savings_goals ADD COLUMN isArchived INTEGER DEFAULT 0');
      } catch (_) {}
    }
    if (oldVersion < 21) {
      try {
        await db.execute("ALTER TABLE debts ADD COLUMN periodicidad TEXT DEFAULT 'Único'");
        await db.execute("ALTER TABLE debts ADD COLUMN currentInstallment INTEGER DEFAULT 0");
        await db.execute("ALTER TABLE debts ADD COLUMN totalInstallments INTEGER DEFAULT 1");
        await db.execute("ALTER TABLE debts ADD COLUMN linkedAccountId TEXT");
        await db.execute("ALTER TABLE debts ADD COLUMN isEssential INTEGER DEFAULT 0");
      } catch (_) {}
    }
    if (oldVersion < 22) {
      try {
        await db.execute("ALTER TABLE subscriptions ADD COLUMN frecuencia TEXT DEFAULT 'monthly'");
        await db.execute("ALTER TABLE subscriptions ADD COLUMN linkedAccountId TEXT");
        await db.execute("ALTER TABLE subscriptions ADD COLUMN nivel_esencial INTEGER DEFAULT 3");
        await db.execute("ALTER TABLE subscriptions ADD COLUMN categoria TEXT DEFAULT 'Entretenimiento'");
        await db.execute("ALTER TABLE subscriptions ADD COLUMN recordatorio_cancelacion TEXT");
        await db.execute("ALTER TABLE subscriptions ADD COLUMN icon TEXT DEFAULT '🎬'");
      } catch (_) {}
    }
    if (oldVersion < 23) {
      try {
        await db.execute("ALTER TABLE budgets ADD COLUMN frecuencia TEXT DEFAULT 'monthly'");
        await db.execute("ALTER TABLE budgets ADD COLUMN startDate TEXT");
        await db.execute("ALTER TABLE budgets ADD COLUMN alertaThreshold REAL DEFAULT 0.8");
        await db.execute("ALTER TABLE budgets ADD COLUMN isIntocable INTEGER DEFAULT 0");
        await db.execute("ALTER TABLE budgets ADD COLUMN categoriaSemantica TEXT DEFAULT 'Flexible'");
      } catch (_) {}
    }
    if (oldVersion < 24) {
      try {
        await db.execute("ALTER TABLE savings_goals ADD COLUMN frecuencia TEXT DEFAULT 'monthly'");
        await db.execute("ALTER TABLE savings_goals ADD COLUMN linkedAccountId TEXT");
        await db.execute("ALTER TABLE savings_goals ADD COLUMN importanciaEstrategica TEXT DEFAULT 'Secundaria'");
        await db.execute("ALTER TABLE savings_goals ADD COLUMN lastContributionDate TEXT");
        await db.execute("ALTER TABLE savings_goals ADD COLUMN categoriaSemantica TEXT DEFAULT 'Otros'");
        await db.execute("ALTER TABLE savings_goals ADD COLUMN status TEXT DEFAULT 'Ahorrando'");
      } catch (_) {}
    }
    if (oldVersion < 25) {
      final tables = ['transactions', 'accounts', 'debts', 'savings_goals', 'life_events', 'budgets', 'subscriptions'];
      for (var table in tables) {
        try {
          await db.execute('ALTER TABLE $table ADD COLUMN lastModifiedAt TEXT');
        } catch (_) {}
        try {
          await db.execute('ALTER TABLE $table ADD COLUMN isDeleted INTEGER DEFAULT 0');
        } catch (_) {}
      }
    }
    if (oldVersion < 26) {
      try {
        await db.execute('ALTER TABLE accounts ADD COLUMN colorHex TEXT');
      } catch (_) {}
    }
    if (oldVersion < 27) {
      try {
        await db.execute('ALTER TABLE accounts ADD COLUMN interestRate REAL');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE accounts ADD COLUMN yieldPeriod TEXT');
      } catch (_) {}
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL';
    const doubleType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL DEFAULT 2';

    await db.execute('''
      CREATE TABLE transactions (
        id $idType,
        title $textType,
        amount $doubleType,
        date $textType,
        isExpense $boolType,
        category $textType,
        notes $textType,
        invoiceId TEXT,
        linkedBudgetTitle TEXT,
        accountId TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id $idType,
        name $textType,
        type $textType,
        balance $doubleType,
        icon $textType,
        creditLimit REAL,
        accountNumber TEXT,
        bankName TEXT,
        cutOffDay INTEGER,
        paymentDueDay INTEGER,
        colorHex TEXT,
        interestRate REAL,
        yieldPeriod TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE invoices (
        id $idType,
        imagePath $textType,
        vendorName TEXT,
        date TEXT,
        totalAmount REAL,
        rawText TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transactionId $textType,
        title $textType,
        amount $doubleType,
        quantity REAL NOT NULL DEFAULT 1.0,
        category TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transaction_tags (
        transactionId $textType,
        tag $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE debts (
        id $idType,
        title $textType,
        totalAmount $doubleType,
        paidAmount $doubleType,
        nextPaymentDate TEXT,
        monthlyPayment $doubleType,
        priority $intType,
        interestRate REAL DEFAULT 0.0,
        periodicidad TEXT DEFAULT 'Único',
        currentInstallment INTEGER DEFAULT 0,
        totalInstallments INTEGER DEFAULT 1,
        linkedAccountId TEXT,
        isEssential INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_goals (
        id $idType,
        title $textType,
        emoji $textType,
        targetAmount $doubleType,
        savedAmount $doubleType,
        targetDate TEXT,
        priority $intType,
        urgencyRank INTEGER DEFAULT 2,
        isArchived INTEGER DEFAULT 0,
        frecuencia TEXT DEFAULT 'monthly',
        linkedAccountId TEXT,
        importanciaEstrategica TEXT DEFAULT 'Secundaria',
        lastContributionDate TEXT,
        categoriaSemantica TEXT DEFAULT 'Otros',
        status TEXT DEFAULT 'Ahorrando'
      )
    ''');

    await db.execute('''
      CREATE TABLE life_events (
        id $idType,
        title $textType,
        type $boolType,
        date $textType,
        budget $doubleType,
        savedAmount REAL NOT NULL DEFAULT 0.0,
        isCompleted $boolType,
        isReserved INTEGER NOT NULL DEFAULT 0,
        priority $intType
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id $idType,
        title $textType,
        emoji $textType,
        amount $doubleType,
        recurrenceDay $boolType,
        isCalendarLinked $boolType,
        priority $intType,
        nextResetDate TEXT,
        frecuencia TEXT DEFAULT 'monthly',
        startDate TEXT,
        alertaThreshold REAL DEFAULT 0.8,
        isIntocable INTEGER DEFAULT 0,
        categoriaSemantica TEXT DEFAULT 'Flexible'
      )
    ''');

    await db.execute('''
      CREATE TABLE subscriptions (
        id $idType,
        title $textType,
        amount $doubleType,
        billingDay $boolType,
        isActive $boolType,
        priority $intType,
        nextPaymentDate TEXT,
        frecuencia TEXT DEFAULT 'monthly',
        linkedAccountId TEXT,
        nivel_esencial INTEGER DEFAULT 3,
        categoria TEXT DEFAULT 'Entretenimiento',
        recordatorio_cancelacion TEXT,
        icon TEXT DEFAULT '🎬'
      )
    ''');
    
    await db.execute('''
      CREATE TABLE behavior_events (
        id $idType,
        type INTEGER NOT NULL,
        category $textType,
        amount $doubleType,
        timestamp $textType,
        context $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE internal_allocations (
        id $idType,
        entityId $textType,
        entityType $textType,
        amount $doubleType,
        date $textType
      )
    ''');
    
    // Performance Indexes
    await db.execute('CREATE INDEX idx_transactions_date ON transactions(date DESC)');
    await db.execute('CREATE INDEX idx_transaction_items_txid ON transaction_items(transactionId)');
    await db.execute('CREATE INDEX idx_transaction_tags_txid ON transaction_tags(transactionId)');
    await db.execute('CREATE INDEX idx_behavior_events_ts ON behavior_events(timestamp DESC)');

    final tables = ['transactions', 'accounts', 'debts', 'savings_goals', 'life_events', 'budgets', 'subscriptions'];
    for (var table in tables) {
      try {
        await db.execute('ALTER TABLE $table ADD COLUMN lastModifiedAt TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE $table ADD COLUMN isDeleted INTEGER DEFAULT 0');
      } catch (_) {}
    }
  }


  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
