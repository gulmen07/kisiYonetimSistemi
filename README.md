# Kişi Yönetim Sistemi (Client-Server REST)

Mobil Programlama dersi vize projesi. Flutter ile yazılmış bir mobil uygulama, ASP.NET Core Web API ile yazılmış
bir sunucuya HTTP/REST üzerinden bağlanır; kişileri listeler, ayrıntısını gösterir, ekler, günceller ve siler.

```
┌──────────────────────┐    HTTP + JSON     ┌──────────────────────────┐    EF Core    ┌─────────────┐
│  mobile_app (Flutter)│ ─────────────────► │ backend_api (ASP.NET Core)│ ────────────► │ persons.db  │
│  Liste / Detay / Form│ ◄───────────────── │ PersonsController         │ ◄──────────── │ (SQLite)    │
└──────────────────────┘  GET POST PUT DEL  └──────────────────────────┘               └─────────────┘
```

| Katman | Teknoloji |
|---|---|
| Mobil istemci | Flutter (Dart) — `http`, `url_launcher` paketleri |
| Sunucu | ASP.NET Core Web API (.NET 10, C#) — Controller tabanlı |
| Veritabanı | SQLite (Entity Framework Core ile), dosya: `backend_api/persons.db` |
| API testi | `http://localhost:5000/api/persons` veya `backend_api/PersonsApi.http` |

## Klasör yapısı

```
KisiYonetimSistemi/
├── backend_api/                 ASP.NET Core Web API
│   ├── Controllers/PersonsController.cs   5 REST ucu (GET, GET/{id}, POST, PUT, DELETE)
│   ├── Models/Person.cs                   Kişi modeli + doğrulama kuralları
│   ├── Data/AppDbContext.cs               EF Core veritabanı bağlamı
│   ├── Program.cs                         Servis kayıtları ve HTTP hattı
│   └── PersonsApi.http                    Hazır örnek istekler
├── mobile_app/                  Flutter uygulaması
│   └── lib/
│       ├── main.dart                      Uygulama girişi, tema
│       ├── models/person.dart             JSON <-> Dart modeli
│       ├── services/api_service.dart      Tüm HTTP istekleri
│       ├── pages/person_list_page.dart    Kişi listesi (ana sayfa)
│       ├── pages/person_detail_page.dart  Kişi detayı, arama/e-posta, düzenle/sil
│       ├── pages/person_form_page.dart    Ekleme ve düzenleme formu
│       ├── widgets/                       Avatar ve hata ekranı bileşenleri
│       └── utils/format.dart              Tarih biçimlendirme
└── BASLATMA-REHBERI.txt         Windows emülatörü başlatma notları
```

## Gereksinimler

- [.NET SDK 10](https://dotnet.microsoft.com/download) (`dotnet --version` → 10.x)
- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x (`flutter --version`)
- Android Studio + Android SDK + bir Android emülatörü (ya da USB hata ayıklaması açık bir telefon)

## 1) API'yi yerelde kurma ve çalıştırma

```bash
cd backend_api
dotnet run
```

1. İlk çalıştırmada NuGet paketleri indirilir, ardından `persons.db` dosyası ve `Persons` tablosu **otomatik**
   oluşturulur. Tablo başlangıçta boştur; uygulamadan kişi ekleyebilirsiniz. Ayrıca SQL Server vb. kurmaya gerek yoktur.
2. Konsolda `Now listening on: http://localhost:5000` yazısını görün.
3. Tarayıcıda **http://localhost:5000/api/persons** adresini açarak kişi listesini JSON olarak kontrol edin. Bu sürümde Swagger devre dışıdır.
   (Visual Studio / VS Code kullanıyorsanız `PersonsApi.http` dosyasındaki hazır istekleri de çalıştırabilirsiniz.)
4. Uygulamadan gelen her istek konsola yazılır: `14:05:12  GET /api/persons -> 200`

Veritabanını sıfırlamak için API'yi durdurun, önce verilerinizi yedekleyin, sonra `backend_api/persons.db` dosyasını silin ve yeniden `dotnet run` yapın.

### API uç noktaları

| Metot | Uç nokta | Açıklama | Başarılı yanıt |
|---|---|---|---|
| GET | `/api/persons` | Tüm kişileri dizi olarak listeler | 200 OK |
| GET | `/api/persons/{id}` | Belirtilen ID'deki kişiyi döner | 200 OK / 404 |
| POST | `/api/persons` | Yeni kişi oluşturur (JSON gövde) | 201 Created / 400 |
| PUT | `/api/persons/{id}` | Kişinin bilgilerini günceller | 204 No Content / 400 / 404 |
| DELETE | `/api/persons/{id}` | Kaydı veritabanından kalıcı siler | 204 No Content / 404 |

Örnek kişi JSON'u:

```json
{
  "id": 1,
  "fullName": "Ahmet Yılmaz",
  "department": "Yazılım Geliştirme",
  "photoUrl": "https://randomuser.me/api/portraits/men/32.jpg",
  "birthPlace": "Adana",
  "birthDate": "1994-04-12",
  "email": "ahmet.yilmaz@sirket.com",
  "phone": "+905550123456"
}
```

Zorunlu alanlar: `fullName`, `department`, `email`, `phone`. Kurala uymayan istekler `400 Bad Request` ile reddedilir.

## 2) Mobil uygulamayı çalıştırma

API çalışırken ikinci bir terminalde:

```bash
cd mobile_app
flutter pub get
flutter run
```

Uygulama varsayılan olarak `http://10.0.2.2:5000` adresine bağlanır. **10.0.2.2, Android emülatörünün içinden
bilgisayarın `localhost`una ulaşmak için kullanılan özel adrestir.** Emülatörde ek ayar gerekmez.

### Gerçek telefonda çalıştırma

1. Telefon ve bilgisayar aynı Wi-Fi ağında olmalı.
2. API'yi ağdaki cihazlara açık başlatın: `dotnet run --launch-profile lan` (0.0.0.0:5000 dinler).
   Windows Güvenlik Duvarı izin isterse "Özel ağlar" için izin verin.
3. Bilgisayarın IP adresini öğrenin: `ipconfig` → "IPv4 Address" (ör. 192.168.1.20).
4. Uygulamayı bu adresle çalıştırın:

```bash
flutter run --dart-define=API_URL=http://192.168.1.20:5000
```

## 3) Derlenmiş test paketi (APK)

Bu GitHub deposunda derlenmiş APK yerine kaynak kod bulunur. Android emülatörü için APK'yı oluşturmak üzere:

```bash
cd mobile_app
flutter pub get
flutter build apk --release
```

- Oluşan dosyayı çalışan emülatörün penceresine sürükleyin veya `adb install build/app/outputs/flutter-apk/app-release.apk` (mobile_app klasöründen) komutunu kullanın.
- Windows başlatıcıyı kullanmak için oluşan APK'yı proje kökündeki `apk/kisi-rehberi.apk` yoluna kopyalayın.
- Uygulamayı açmadan önce API'nin (`dotnet run`) çalıştığından emin olun.

Gerçek telefon için kendi IP adresinizle yeniden derleyin:

```bash
cd mobile_app
flutter build apk --release --dart-define=API_URL=http://192.168.1.20:5000
```

Çıktı: `mobile_app/build/app/outputs/flutter-apk/app-release.apk`

## Uygulama özellikleri

- **Kişi Listesi:** API'den gelen kişiler kaydırılabilir listede; solda dairesel ağ fotoğrafı, kalın Ad-Soyad,
  altında departman. Aşağı çekince yenilenir. Sağ altta **+** (FAB) ile yeni kişi formu açılır.
- **Kişi Detayı:** Kişi, listeden ID'si ile açılır (`GET /api/persons/{id}`). Üstte büyük fotoğraf, ortada ad ve
  departman, altta Doğum Yeri, Doğum Tarihi, E-posta ve Telefon. E-postaya dokununca posta uygulaması (`mailto:`),
  telefona dokununca arama ekranı (`tel:`) açılır. En altta sabit **Düzenle** ve **Kişiyi Sil** butonları.
- **Silme:** Onay diyaloğu → `DELETE` → listeye dönüş.
- **Ekleme / Düzenleme:** Aynı form; alan doğrulamaları, takvimden doğum tarihi seçimi, fotoğraf önizlemesi.
- **Hata durumları:** Sunucuya ulaşılamazsa ya da zaman aşımı olursa anlaşılır mesaj ve "Tekrar dene" butonu.

## Testler

```bash
cd mobile_app
flutter analyze
flutter test
```

## Sorun giderme

| Belirti | Çözüm |
|---|---|
| Uygulamada "Sunucuya bağlanılamadı" | API çalışıyor mu? Tarayıcıda `http://localhost:5000/api/persons` açılıyor mu? |
| Gerçek telefonda bağlanamıyor | `--launch-profile lan` ile başlatın, güvenlik duvarına izin verin, `API_URL`'deki IP'yi kontrol edin. |
| Profil fotoğrafları görünmüyor | Emülatörün internet bağlantısını kontrol edin (fotoğraflar randomuser.me'den gelir). |
| `5000` portu dolu | `Properties/launchSettings.json` içindeki portu ve uygulamadaki `API_URL`'yi değiştirin. |
| Veriler karıştı | API'yi durdurun, verilerinizi yedekleyin, `persons.db` dosyasını silin, yeniden başlatın. |
