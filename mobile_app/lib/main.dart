import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'pages/person_list_page.dart';

// flutter uygulamasini baslatmak 
void main() {
  runApp(const KisiRehberiApp());
}

class KisiRehberiApp extends StatelessWidget {
  const KisiRehberiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kişi Rehberi', //uygulmama basligi
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),//renk ve tasarim ayarlarini belirler
      
      locale: const Locale('tr', 'TR'),//uygulama dilini turkce ayarlar
      supportedLocales: const [Locale('tr', 'TR')],//desteklenen dili belirler
      localizationsDelegates: GlobalMaterialLocalizations.delegates,//flutterin hazir bilesenlerindeki turkce metinleri etkinlestirir
      home: const PersonListPage(),//uygulama acildiginde ilk once kisi listesini gosterir
    );
  }
}
