# mobile_app — Kişi Rehberi (Flutter)

Kişi Yönetim Sistemi'nin mobil istemcisi. Kurulum ve çalıştırma adımları için kök klasördeki
[README.md](../README.md) dosyasına bakın.

Kısaca:

```bash
flutter pub get
flutter run                                              # Android emülatörü (API: http://10.0.2.2:5000)
flutter run --dart-define=API_URL=http://192.168.1.20:5000   # Gerçek telefon
```

Kullanılan paketler:

| Paket | Neden |
|---|---|
| `http` | REST API'ye GET/POST/PUT/DELETE istekleri |
| `url_launcher` | E-posta (`mailto:`) ve telefon (`tel:`) uygulamalarını açmak |
| `flutter_localizations` | Takvim ve hazır metinlerin Türkçe görünmesi |
