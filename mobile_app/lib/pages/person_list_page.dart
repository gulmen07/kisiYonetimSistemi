//kisi listesi nasil calisiyor
import 'package:flutter/material.dart';

import '../models/person.dart';
import '../services/api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/person_avatar.dart';
import 'person_detail_page.dart';
import 'person_form_page.dart';
//sunucudan kisileri getirmek ekranda listelemek ve kullaniciyi diger sayfalara yonlendirmek

class PersonListPage extends StatefulWidget {
  const PersonListPage({super.key});

  @override
  State<PersonListPage> createState() => _PersonListPageState();//sayfanin durumunu yonetecek sinifi olusturur
}
//api baglantisi
class _PersonListPageState extends State<PersonListPage> {//kisi listesiyle ilgili islemleri yoneten sinif
  final ApiService _api = ApiService();//sunucuyla iletisim
  late Future<List<Person>> _personsFuture;//sunucudan gelecek kisi listesini tutar

 

  @override
  void initState() {
    super.initState();
    _personsFuture = _api.getPersons(); // Sayfa acilinca bir kez istek at. butun kisilerin getirilmesini baslatir
  }


  void _loadPersons() {//kisi listesini yenileyen metod
    setState(() {
      _personsFuture = _api.getPersons();//sunucudan kisi listesini yeniden ister
    });
  }

  
  
  Future<void> _openDetail(Person person) async {//secilen kisinin detay sayfasini acar
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PersonDetailPage(personId: person.id!),//secilen kisinin id sini detay sayfasina gonderir
      ),
    );
    _loadPersons();
  }

  /// yeni kisi ekleme formunu acar ve kayit sonrasi listeyi yeniler
  Future<void> _openAddForm() async {//yeni kisi ekleme ekranini acar 
    final saved = await Navigator.push<bool>(//form sayfasiini acar ve sonucu bekler
      context,
      MaterialPageRoute(builder: (context) => const PersonFormPage()),
    );
    if (saved == true) {//basarili kayit yapildiysa
      _loadPersons();//listeyi yeniler
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kişi Listesi')),
      // FutureBuilder: Future'ın durumuna göre (bekliyor / hata / veri geldi) farklı arayüz çizer.
      body: FutureBuilder<List<Person>>(//veri gelmesini takip ediyor ona gore arayuz
        future: _personsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {//yukleme gostergeesi
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(//hataekrani 
              message: snapshot.error.toString(),
              onRetry: _loadPersons,
            );
          }

          final persons = snapshot.data!;
          if (persons.isEmpty) {
            return const Center(
              child: Text('Henüz kişi yok. + butonuyla ekleyin.'),
            );
          }

          // Asagi cekince yenile.
          return RefreshIndicator(
            onRefresh: () async => _loadPersons(),
            // ListView.builder: yalnızca ekranda görünen satırları oluşturur (uzun listelerde verimli).
            child: ListView.builder(         //kisileri alt alta listeler
              padding: const EdgeInsets.only(top: 8, bottom: 88),
              itemCount: persons.length, //kisisayisi
              itemBuilder: (context, index) {
                final person = persons[index];//siradakini sec
                return Card(//kisi icin kart olusturur
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: ListTile(//kisi bilgilerinin gosterilecegi satiri olusturur
                    leading: PersonAvatar(//kisinin fotogragini gosterir
                      photoUrl: person.photoUrl,
                      name: person.fullName,
                      radius: 26,
                    ),
                    title: Text(
                      person.fullName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(person.department),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDetail(person),//kisiye basildiginda detay sayfasini acar
                  ),
                );
              },
            ),
          );
        },
      ),//kisi ekleme butonu 
      floatingActionButton: FloatingActionButton(//sag alttaki butonu olusturur
        onPressed: _openAddForm,//basilinca yeni kisi formunu acar
        tooltip: 'Yeni kişi',
        child: const Icon(Icons.add),//butonun ustundeki arti simgesi
      ),
    );
  }
}
