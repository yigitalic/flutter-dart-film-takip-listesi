import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/movie.dart';
import 'add_edit_movie_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie; // Hangi filmin detayına bakıldığını tutan değişken
  const MovieDetailScreen({Key? key, required this.movie}) : super(key: key);

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late Movie currentMovie; // Ekranda göstereceğimiz güncel film nesnesi
  final _reviewController = TextEditingController(); // Yorum yazma kutusunu kontrol eden araç
  double _currentRating = 0.0; // Filmin puanı

  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında filmin bilgilerini ekrana ve değişkenlere aktarıyoruz
    currentMovie = widget.movie;
    _reviewController.text = currentMovie.review;
    _currentRating = currentMovie.rating;
  }

  // Filmi veritabanından silen fonksiyon
  void _deleteMovie() async {
    await DatabaseHelper.instance.deleteMovie(currentMovie.id!);
    if (mounted) Navigator.pop(context); // Silindikten sonra bir önceki sayfaya dön
  }

  // Kullanıcının yazdığı yorumu ve verdiği puanı kaydeden fonksiyon
  void _saveReviewAndRating() async {
    currentMovie.review = _reviewController.text;
    currentMovie.rating = _currentRating;
    currentMovie.isWatched = 1; // Yorum yazıldığına göre filmi otomatik "İzlendi" yap
    
    await DatabaseHelper.instance.updateMovie(currentMovie); // Veritabanını güncelle
    setState(() {}); // Ekranı yenile
    
    // Alt kısımda ufak bir bilgi mesajı çıkar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('İnceleme kaydedildi!')),
    );
  }

  // Filmi "İzlendi" / "İzlenmedi" olarak değiştiren fonksiyon
  void _toggleWatched() async {
    setState(() {
      // Eğer 1 ise 0 yap, 0 ise 1 yap (Tersine çevir)
      if (currentMovie.isWatched == 1) {
        currentMovie.isWatched = 0;
      } else {
        currentMovie.isWatched = 1;
      }
    });
    await DatabaseHelper.instance.updateMovie(currentMovie); // Veritabanını güncelle
  }
  
  // Filmi favorilere ekleyen veya çıkaran fonksiyon
  void _toggleFavorite() async {
    setState(() {
      if (currentMovie.isFavorite == 1) {
        currentMovie.isFavorite = 0;
      } else {
        currentMovie.isFavorite = 1;
      }
    });
    await DatabaseHelper.instance.updateMovie(currentMovie); // Veritabanını güncelle
    
    // Alt tarafta ufak bir mesaj göster
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(currentMovie.isFavorite == 1 ? 'Favorilere Eklendi 💖' : 'Favorilerden Çıkarıldı 💔'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(currentMovie.title), // Başlıkta filmin adını göster
        actions: [
          // Sağ üstteki Kalp (Favori) butonu
          IconButton(
            icon: Icon(
              currentMovie.isFavorite == 1 ? Icons.favorite : Icons.favorite_border,
              color: currentMovie.isFavorite == 1 ? Colors.pink : Colors.white,
            ),
            onPressed: _toggleFavorite,
          ),
          // Sağ üstteki Düzenle (Kalem) butonu
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              // Düzenleme sayfasına yönlendir
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditMovieScreen(movie: currentMovie),
                ),
              );
              // Geri dönünce veritabanından güncel halini çek ve ekranı yenile
              final dbMovies = await DatabaseHelper.instance.getAllMovies();
              setState(() {
                // Listede dolaşarak ID'si aynı olanı bul (Student friendly)
                for (var i = 0; i < dbMovies.length; i++) {
                  if (dbMovies[i].id == currentMovie.id) {
                    currentMovie = dbMovies[i];
                  }
                }
              });
            },
          ),
          // Sağ üstteki Çöp Kutusu (Silme) butonu
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              // Silmeden önce kullanıcıya emin misin diye soran bir pencere (Dialog) aç
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Silmek istediğine emin misin?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
                    TextButton(onPressed: () {
                      Navigator.pop(ctx);
                      _deleteMovie(); // Silme fonksiyonunu çağır
                    }, child: const Text('Sil', style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ortadaki devasa film ikonu
            Center(
              child: Icon(Icons.movie_filter, size: 100, color: Colors.indigo.shade300),
            ),
            const SizedBox(height: 20),
            
            // Filmin Bilgileri
            Text('Film Adı: ${currentMovie.title}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Türü: ${currentMovie.genre}', style: const TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 20),
            
            // İzlendi Anahtarı (Switch)
            SwitchListTile(
              title: const Text('İzlendi olarak işaretle', style: TextStyle(fontSize: 18)),
              value: currentMovie.isWatched == 1,
              onChanged: (val) => _toggleWatched(),
              activeThumbColor: Colors.green,
            ),
            const Divider(height: 40, thickness: 1),
            
            // EĞER FİLM İZLENDİYSE PUAN VE YORUM KISMINI GÖSTER
            if (currentMovie.isWatched == 1) ...[
              const Text('Puanın (1-5):', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              // Puan verme kaydırıcısı
              Slider(
                value: _currentRating,
                min: 0,
                max: 5,
                divisions: 10, // 0.5'lik artışlar için
                label: _currentRating.toString(),
                onChanged: (val) {
                  setState(() {
                    _currentRating = val;
                  });
                },
              ),
              const SizedBox(height: 10),
              // Yorum yazma kutusu
              TextField(
                controller: _reviewController,
                maxLines: 4, // 4 satırlık geniş kutu
                decoration: const InputDecoration(
                  labelText: 'Kişisel Yorumun',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              // İnceleme Kaydet butonu
              ElevatedButton.icon(
                onPressed: _saveReviewAndRating,
                icon: const Icon(Icons.save),
                label: const Text('İncelemeyi Kaydet'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              )
            ] 
            // EĞER FİLM İZLENMEDİYSE BİR UYARI YAZISI GÖSTER
            else ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text('İnceleme eklemek için filmi "İzlendi" olarak işaretleyin.', textAlign: TextAlign.center),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}
