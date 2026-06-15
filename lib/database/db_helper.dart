import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';

class DatabaseHelper {
  // Sınıfın tek bir örneği (instance) olmasını sağlıyoruz (Singleton deseni)
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Veritabanını getir, eğer yoksa oluştur
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('movies.db'); // Veritabanı dosyasının adı
    return _database!;
  }

  // Veritabanı bağlantısını ve dosyasını başlatan fonksiyon
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath(); // Telefonun veritabanı klasörü
    final path = join(dbPath, filePath); // Dosya yolunu birleştir

    return await openDatabase(
      path,
      version: 2, // Versiyonu 2'ye çıkardık (eski tabloyu silip yenilemesi için)
      onCreate: _createDB, // İlk kez açıldığında tabloyu oluştur
      onUpgrade: (db, oldVersion, newVersion) async {
        // Eğer veritabanı sürümü artarsa, eski tabloyu sil ve yeni sütunlarla tekrar oluştur
        await db.execute('DROP TABLE IF EXISTS movies');
        await _createDB(db, newVersion);
      },
    );
  }

  // Tablo oluşturma sorgusu (SQL Command)
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        genre TEXT NOT NULL,
        is_watched INTEGER NOT NULL,
        rating REAL NOT NULL,
        review TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // Yeni film ekleme fonksiyonu
  Future<int> insertMovie(Movie movie) async {
    final db = await instance.database;
    return await db.insert('movies', movie.toMap());
  }

  // Tüm filmleri getirme fonksiyonu
  Future<List<Movie>> getAllMovies() async {
    final db = await instance.database;
    // Filmleri son eklenenden (id DESC) ilk eklenene doğru sıralayarak getir
    final result = await db.query('movies', orderBy: 'id DESC');
    
    // Veritabanı sonuçlarını Movie listesine çeviriyoruz
    List<Movie> movieList = [];
    for (var i = 0; i < result.length; i++) {
      movieList.add(Movie.fromMap(result[i]));
    }
    return movieList;
  }

  // Film güncelleme (düzenleme veya favoriye alma) fonksiyonu
  Future<int> updateMovie(Movie movie) async {
    final db = await instance.database;
    return db.update(
      'movies',
      movie.toMap(),
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  // Film silme fonksiyonu
  Future<int> deleteMovie(int id) async {
    final db = await instance.database;
    return await db.delete(
      'movies',
      where: 'id = ?',
      whereArgs: [id], // Hangi id'ye sahip film silinecek
    );
  }
  
  // Tüm veritabanını temizleme (Ayarlar sayfası için)
  Future<void> deleteAllMovies() async {
    final db = await instance.database;
    await db.delete('movies');
  }
}
