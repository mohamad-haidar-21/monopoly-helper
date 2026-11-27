import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'monopoly_helper.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE chance_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        is_used INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE chest_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        is_used INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // -------------------------
  // Chance Cards
  // -------------------------

  Future<List<Map<String, dynamic>>> getChanceCards() async {
    final db = await database;

    return await db.query(
      'chance_cards',
      orderBy: 'id ASC',
    );
  }

  Future<int> insertChanceCard(String text) async {
    final db = await database;

    return await db.insert(
      'chance_cards',
      {
        'text': text,
      },
    );
  }

  Future<Map<String, dynamic>?> getRandomChanceCard() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT *
    FROM chance_cards
    WHERE is_used = 0
    ORDER BY RANDOM()
    LIMIT 1
  ''');

    if (result.isEmpty) {
      return null;
    }

    final card = result.first;

    await db.update(
      'chance_cards',
      {'is_used': 1},
      where: 'id = ?',
      whereArgs: [card['id']],
    );

    return card;
  }
  Future<void> resetChanceCards() async {
    final db = await database;

    await db.update(
      'chance_cards',
      {'is_used': 0},
    );
  }

  // -------------------------
  // Chest Cards
  // -------------------------

  Future<List<Map<String, dynamic>>> getChestCards() async {
    final db = await database;

    return await db.query(
      'chest_cards',
      orderBy: 'id ASC',
    );
  }

  Future<int> insertChestCard(String text) async {
    final db = await database;

    return await db.insert(
      'chest_cards',
      {
        'text': text,
      },
    );
  }

  Future<Map<String, dynamic>?> getRandomChestCard() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT *
    FROM chest_cards
    WHERE is_used = 0
    ORDER BY RANDOM()
    LIMIT 1
  ''');

    if (result.isEmpty) {
      return null;
    }

    final card = result.first;

    await db.update(
      'chest_cards',
      {'is_used': 1},
      where: 'id = ?',
      whereArgs: [card['id']],
    );

    return card;
  }
  Future<void> resetChestCards() async {
    final db = await database;

    await db.update(
      'chest_cards',
      {'is_used': 0},
    );
  }
  Future<void> initializeCards() async {
    final db = await database;

    final chanceCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM chance_cards',
      ),
    );

    final chestCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM chest_cards',
      ),
    );

    if (chanceCount == 0 && chestCount == 0) {
      await insertInitialCards();
    }
  }
  Future<void> insertInitialCards() async {
    final db = await database;

    // =========================
    // CHANCE CARDS - النصيب
    // =========================

    final chanceCards = <String>[
      'إن بنايتك تعود عليك بالنفع، إقبض مبلغ 1500 ليرة',
      'إذهب الى شارع الحمرا',
      'لقد اطلق سراحك من السجن',
      'غرامة على مخالفة السرعة 200 ليرة',
      'اذهب الى محطة فرن الشباك، فإذا مررت بمنزلة الانطلاق اقبض مبلغ 2000 ليرة',
      'عليك ان تجري الإصلاحات اللازمة في بيوتك كلها، لكل بيت 250 ليرة ولكل فندق 1000 ليرة',
      'عليك ان تسدد الضرائب التالية العائدة الى اصلاح شبكة الطرق: 400 عن كل بيت و 1150 لكل فندق',
      'غرامة على سرعة قيادة السيارة 150 ليرة',
      'يسدد لك البنك ارباح قدرها 500 ليرة',
      'ارجع ثلاث منازل للوراء',
      'لقد ربحت جائزة الكلمات المتقاطعة، اقبض 1000 ليرة',
      'إذهب الى سوق الطويلة فإذا مررت بمنزلة الانطلاق اقبض 2000 ليرة',
      'تقدم الى شارع الجمارك فإذا مررت بمنزلة الانطلاق اقبض 2000 ليرة',
      'ادفع اقساط مدرسة وقدرها 1500 ليرة',
      'ادخل الى السجن، لا تمر بمنزلة الانطلاق، لا تقبض 2000 ليرة',
      'تقدم الى منزلة الانطلاق',
    ];

    // =========================
    // CHEST CARDS - الصندوق
    // =========================

    final chestCards = <String>[
      'إنك تجني من مبيع اسهمك مبلغ 500 ليرة',
      'اقبض ما يعود اليك من اسهمك وقدره 250 ليرة',
      'ان صندوق الضمان يرجع لك 200 ليرة من اصل ما دفعته',
      'أخطأ المصرف في الحساب لمصلحتك، اقبض 2000 ليرة',
      'ادخل الى السجن، لا تمر بمنزلة الانطلاق، لا تقبض 2000 ليرة',
      'سدد قيمة بوليصة تأمينك وهي 500 ليرة',
      'اذهب الى منزلة الانطلاق',
      'ادفع غرامة وقدرها 100 وإلا فاسحب ورقة نصيب',
      'لقد فزت بالجائزة الثانية في المباراة الرياضية، اقبض 100 ليرة',
      'لقد أطلق سراحك من السجن',
      'إنك ترث مبلغ 1000 ليرة',
      'عد الى كورنيش النهر',
      'اقبض إيرادك السنوي وقدره 1000 ليرة',
      'ادفع الى المستشفى مبلغ 1000 ليرة',
      'سدد حساب الطبيب البالغ 500 ليرة',
      'إنه عيد ميلادك، فعلى كل لاعب أن يعطيك 100 ليرة',
    ];

    // Insert Chance cards
    for (final text in chanceCards) {
      await db.insert(
        'chance_cards',
        {
          'text': text,
          'is_used': 0,
        },
      );
    }

    // Insert Chest cards
    for (final text in chestCards) {
      await db.insert(
        'chest_cards',
        {
          'text': text,
          'is_used': 0,
        },
      );
    }
  }
  Future<void> deleteLocalDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(
      databasePath,
      'monopoly_helper.db',
    );

    await databaseFactory.deleteDatabase(path);

    _database = null;
  }
  }
