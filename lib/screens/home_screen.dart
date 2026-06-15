import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/movie.dart';
import 'movie_list_screen.dart';
import 'add_edit_movie_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Ekranda göstereceğimiz istatistik değişkenleri
  int totalMovies = 0;
  int watchedMovies = 0;
  int favoriteMovies = 0;

  @override
  void initState() {
    super.initState();
    _refreshStats(); // Sayfa ilk açıldığında veritabanından bilgileri yükle
  }

  // Veritabanından filmleri çekip sayılarını hesaplayan fonksiyon
  Future<void> _refreshStats() async {
    List<Movie> movies = await DatabaseHelper.instance.getAllMovies();
    
    int tempWatched = 0;
    int tempFavorite = 0;

    // Döngü kullanarak izlenenleri ve favorileri sayıyoruz
    for (int i = 0; i < movies.length; i++) {
      if (movies[i].isWatched == 1) {
        tempWatched++;
      }
      if (movies[i].isFavorite == 1) {
        tempFavorite++;
      }
    }

    setState(() {
      totalMovies = movies.length;
      watchedMovies = tempWatched;
      favoriteMovies = tempFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CineList Ana Sayfa'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              // Ayarlar sayfasına git
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
              _refreshStats(); // Geri dönünce verileri yenile
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // İstatistik Kartlarını çağırıyoruz
            _buildStatCard('Toplam Film', totalMovies, Colors.blue),
            const SizedBox(height: 10),
            _buildStatCard('İzlenenler', watchedMovies, Colors.green),
            const SizedBox(height: 10),
            _buildStatCard('Favoriler', favoriteMovies, Colors.pink),
            
            const Spacer(), // Ekranın altına itmek için boşluk bırak
            
            // Yönlendirme Butonları (Yan Yana)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MovieListScreen()),
                      );
                      _refreshStats();
                    },
                    icon: const Icon(Icons.list),
                    label: const Text('Filmler'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const FavoritesScreen()),
                      );
                      _refreshStats();
                    },
                    icon: const Icon(Icons.favorite),
                    label: const Text('Favoriler'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                      backgroundColor: Colors.pink.shade50,
                      foregroundColor: Colors.pink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            
            // Yeni Film Ekle Butonu
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddEditMovieScreen()),
                );
                _refreshStats();
              },
              icon: const Icon(Icons.add),
              label: const Text('Yeni Film Ekle'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                textStyle: const TextStyle(fontSize: 18),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Kart tasarımını oluşturan yardımcı bir widget fonksiyonu
  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            CircleAvatar(
              backgroundColor: color,
              radius: 25,
              child: Text(
                count.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
