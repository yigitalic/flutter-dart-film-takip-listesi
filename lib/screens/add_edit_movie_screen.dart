import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/movie.dart';

class AddEditMovieScreen extends StatefulWidget {
  final Movie? movie; // Eğer düzenleme yapıyorsak dolu gelecek, yeni ekliyorsak boş (null)
  const AddEditMovieScreen({Key? key, this.movie}) : super(key: key);

  @override
  State<AddEditMovieScreen> createState() => _AddEditMovieScreenState();
}

class _AddEditMovieScreenState extends State<AddEditMovieScreen> {
  // Form işlemlerini kontrol etmek için bir anahtar (Key) oluşturuyoruz
  final _formKey = GlobalKey<FormState>();
  
  // Kullanıcının gireceği verileri tutacak değişkenler
  String title = '';
  String genre = '';

  @override
  void initState() {
    super.initState();
    // Eğer düzenleme sayfasına geldiysek, eski bilgileri inputlara doldur
    if (widget.movie != null) {
      title = widget.movie!.title;
      genre = widget.movie!.genre;
    }
  }

  // Kaydet butonuna basıldığında çalışacak fonksiyon
  void _saveMovie() async {
    // Eğer formdaki girilen veriler geçerliyse (hata yoksa)
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save(); // Formu kaydet ve değişkenlere verileri aktar
      
      // Filmin yeni mi ekleneceğini yoksa güncelleneceğini mi kontrol ediyoruz
      if (widget.movie != null) {
        // Güncelleme işlemi
        final updatedMovie = Movie(
          id: widget.movie!.id, // Mevcut ID'yi koruyoruz
          title: title,
          genre: genre,
          isWatched: widget.movie!.isWatched,
          rating: widget.movie!.rating,
          review: widget.movie!.review,
          isFavorite: widget.movie!.isFavorite,
        );
        await DatabaseHelper.instance.updateMovie(updatedMovie); // Veritabanında güncelle
      } else {
        // Yeni film ekleme işlemi
        final newMovie = Movie(
          title: title,
          genre: genre,
        );
        await DatabaseHelper.instance.insertMovie(newMovie); // Veritabanına kaydet
      }
      
      // İşlem bitince sayfayı kapatıp geri dön
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Eklenen duruma göre başlık değişiyor
        title: Text(widget.movie == null ? 'Yeni Film Ekle' : 'Filmi Düzenle'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // Form anahtarımızı bağlıyoruz
          child: Column(
            children: [
              // Film Adı Input Alanı
              TextFormField(
                initialValue: title,
                decoration: const InputDecoration(
                  labelText: 'Film Adı',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.movie),
                ),
                // Hata kontrolü (Validation): Boş bırakılamaz
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Film adı boş bırakılamaz';
                  }
                  return null; // Hata yoksa null döneriz
                },
                onSaved: (value) => title = value!,
              ),
              const SizedBox(height: 16),
              
              // Film Türü Input Alanı
              TextFormField(
                initialValue: genre,
                decoration: const InputDecoration(
                  labelText: 'Türü (Örn: Aksiyon, Komedi, Dram)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                // Hata kontrolü (Validation): Boş bırakılamaz
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tür boş bırakılamaz';
                  }
                  return null;
                },
                onSaved: (value) => genre = value!,
              ),
              const SizedBox(height: 24),
              
              // Kaydet Butonu
              ElevatedButton(
                onPressed: _saveMovie,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
