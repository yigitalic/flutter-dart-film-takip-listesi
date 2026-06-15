import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  // Tüm veritabanını silme fonksiyonu
  void _deleteAllData(BuildContext context) async {
    // Emin misin diye sormak için AlertDialog (Pencere) açıyoruz
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tüm Verileri Sil'),
        content: const Text('Eklenen tüm filmler kalıcı olarak silinecek. Emin misin?'),
        actions: [
          // İptal Butonu
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Pencereyi kapat
            }, 
            child: const Text('İptal')
          ),
          // Sil Butonu
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Pencereyi kapat
              
              // Veritabanındaki tablonun içini tamamen temizle
              await DatabaseHelper.instance.deleteAllMovies();
              
              if (context.mounted) {
                // Altta kısa bir bilgilendirme mesajı göster
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tüm filmler başarıyla silindi.')),
                );
                // Ayarlar sayfasını kapatıp Ana Sayfaya dön
                Navigator.pop(context); 
              }
            },
            child: const Text('Evet, Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar & Hakkında'),
      ),
      body: ListView(
        children: [
          // Hakkında kısmı
          const ListTile(
            leading: Icon(Icons.info, color: Colors.indigo),
            title: Text('Uygulama Hakkında'),
            subtitle: Text('CineList, Flutter ve SQLite kullanılarak geliştirilmiş bir final projesi uygulamasıdır.\nSürüm: 1.0.0'),
          ),
          const Divider(), // Araya ince bir çizgi çeker
          
          // Verileri Sıfırlama Butonu
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Tüm Verileri Sıfırla', style: TextStyle(color: Colors.red)),
            subtitle: const Text('Veritabanındaki her şeyi kalıcı olarak siler'),
            onTap: () {
              // Tıklandığında üstte yazdığımız fonksiyonu çağır
              _deleteAllData(context);
            },
          ),
        ],
      ),
    );
  }
}
