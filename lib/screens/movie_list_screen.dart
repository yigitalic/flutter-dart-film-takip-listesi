import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/movie.dart';
import 'add_edit_movie_screen.dart';
import 'movie_detail_screen.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({Key? key}) : super(key: key);

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Movie> allMovies = []; // Veritabanındaki tüm filmler

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // 2 sekmeli (tab) bir yapı kuruyoruz
    _refreshMovies(); // Sayfa açılınca filmleri getir
  }

  // Veritabanından filmleri çekip state'i (ekranı) güncelleyen fonksiyon
  Future<void> _refreshMovies() async {
    final data = await DatabaseHelper.instance.getAllMovies();
    setState(() {
      allMovies = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Filmleri izlenecekler ve izlenenler olarak iki ayrı listeye ayırıyoruz
    List<Movie> toWatch = [];
    List<Movie> watched = [];

    // Basit bir döngü ile listeleri dolduralım
    for (int i = 0; i < allMovies.length; i++) {
      if (allMovies[i].isWatched == 0) {
        toWatch.add(allMovies[i]); // Henüz izlenmeyenler
      } else {
        watched.add(allMovies[i]); // İzlenmiş olanlar
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filmlerim'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.watch_later), text: 'İzlenecekler'),
            Tab(icon: Icon(Icons.check_circle), text: 'İzlenenler'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Sekme: İzlenecekler
          _buildMovieList(toWatch),
          // 2. Sekme: İzlenenler
          _buildMovieList(watched),
        ],
      ),
      // Sağ alt köşedeki yeni film ekleme butonu
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          // Yeni film ekleme sayfasına gidiyoruz
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddEditMovieScreen()),
          );
          // Geri dönünce listeyi yeniliyoruz ki yeni eklenen film görünsün
          _refreshMovies();
        },
      ),
    );
  }

  // Listeyi ekranda çizen (render) yardımcı fonksiyon
  Widget _buildMovieList(List<Movie> movies) {
    if (movies.isEmpty) {
      return const Center(child: Text('Burada henüz film yok.'));
    }
    // ListView.builder çok sayıda veriyi performanslı bir şekilde listelemeye yarar
    return ListView.builder(
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.indigo.shade100,
              child: const Icon(Icons.movie, color: Colors.indigo),
            ),
            title: Text(movie.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(movie.genre), // Filmin türünü alt başlık yaptık
            // Eğer izlendiyse puanını göster, izlenmediyse sağa doğru ok göster
            trailing: movie.isWatched == 1 
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      Text(' ${movie.rating}', style: const TextStyle(fontSize: 16)),
                    ],
                  )
                : const Icon(Icons.arrow_forward_ios),
            onTap: () async {
              // Tıklandığında filmin detay sayfasına git
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MovieDetailScreen(movie: movie)),
              );
              _refreshMovies(); // Geri dönünce güncelle
            },
          ),
        );
      },
    );
  }
}
