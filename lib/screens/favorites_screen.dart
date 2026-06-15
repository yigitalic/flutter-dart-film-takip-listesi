import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/movie.dart';
import 'movie_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  // Ekranda gösterilecek favori filmlerin listesi
  List<Movie> favoriteMovies = [];

  @override
  void initState() {
    super.initState();
    _refreshFavorites(); // Sayfa açılınca favorileri getir
  }

  // Veritabanından filmleri çekip favorileri filtreleyen fonksiyon
  Future<void> _refreshFavorites() async {
    final allMovies = await DatabaseHelper.instance.getAllMovies();
    
    List<Movie> tempFavorites = [];
    
    // Basit bir döngüyle favori olanları (isFavorite == 1) buluyoruz
    for (int i = 0; i < allMovies.length; i++) {
      if (allMovies[i].isFavorite == 1) {
        tempFavorites.add(allMovies[i]);
      }
    }
    
    // Ekranı yeni verilerle güncelliyoruz
    setState(() {
      favoriteMovies = tempFavorites;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favori Filmlerim'),
      ),
      // Eğer favori listesi boşsa ortaya uyarı metni yaz
      body: favoriteMovies.isEmpty
          ? const Center(
              child: Text(
                'Henüz favorilere eklenmiş bir film yok.\nFilmleri kalpleyip buraya ekleyebilirsin.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            )
          // Eğer doluysa ListView ile listele
          : ListView.builder(
              itemCount: favoriteMovies.length, // Kaç tane favori var?
              itemBuilder: (context, index) {
                final movie = favoriteMovies[index]; // Sıradaki film
                
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  elevation: 2,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.pink,
                      child: Icon(Icons.favorite, color: Colors.white), // Pembe yuvarlak kalp ikonu
                    ),
                    title: Text(movie.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(movie.genre),
                    trailing: const Icon(Icons.arrow_forward_ios), // Sağa giden küçük ok
                    onTap: () async {
                      // Filme tıklanınca detay sayfasına gönder
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => MovieDetailScreen(movie: movie)),
                      );
                      // Geri dönünce favoriler listesini tekrar yenile (belki favoriden çıkardı)
                      _refreshFavorites();
                    },
                  ),
                );
              },
            ),
    );
  }
}
