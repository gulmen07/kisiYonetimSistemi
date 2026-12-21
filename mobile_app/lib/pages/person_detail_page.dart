import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/person.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import '../widgets/error_view.dart';
import '../widgets/person_avatar.dart';
import 'person_form_page.dart';
//secilen kisinin bilgilerini gostermek duzenleme ve silme islemlerini baslatmak

class PersonDetailPage extends StatefulWidget {
  final int personId;//gosterilecek kisinin id numarasini tutar

  const PersonDetailPage({super.key, required this.personId});//kisinini id numarasini alir

  @override
  State<PersonDetailPage> createState() => _PersonDetailPageState();
}

class _PersonDetailPageState extends State<PersonDetailPage> {//detay sayfasinin islemlerini yonetir
  final ApiService _api = ApiService();//backend ile istisim kurmak icin yararlanilir
  late Future<Person> _personFuture;

  @override
  void initState() {
    super.initState();
    _personFuture = _api.getPerson(widget.personId);
  }

  void _loadPerson() {
    setState(() {
      _personFuture = _api.getPerson(widget.personId);
    });
  }

  
  Future<void> _launch(Uri uri) async {//acilacak telefon veya e posta adresini alir
    final opened = await launchUrl(uri);//telefonda uygun uygulamayi acmayi dener
    if (!opened && mounted) {
      _showMessage('Bu işlem için uygun bir uygulama bulunamadı.');//acilmazsa
    }
  }

  
  Future<void> _edit(Person person) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => PersonFormPage(person: person)),
    );
    if (saved == true) {
      _loadPerson();
    }
  }

  //kisiyi silmeden once kullanicadan onay almak
  Future<void> _confirmDelete(Person person) async {
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kişiyi sil'),
        content: Text(
          '${person.fullName} kalıcı olarak silinecek. Emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
      //onay gelirse backend uzerinden silmek ve geri donmek
    try {
      await _api.deletePerson(person.id!);
     
      if (!mounted) return;
      _showMessage('${person.fullName} silindi.');
      Navigator.pop(context); 
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kişi Detay Bilgileri')),
      body: FutureBuilder<Person>(
        future: _personFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: _loadPerson,
            );
          }
          return _buildDetail(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildDetail(Person person) {
    final theme = Theme.of(context);

    return Column(
      children: [
        
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 8),
              Center(
                child: PersonAvatar(//kisinin fotografini gosterir
                  photoUrl: person.photoUrl,
                  name: person.fullName,//fotograf yoksa adinin bas harfi
                  radius: 64,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                person.fullName,//ad soyad gosterir
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                person.department,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    _infoTile(
                      Icons.place,
                      'Doğum Yeri',
                      person.birthPlace ?? '-',
                    ),
                    _infoTile(
                      Icons.cake,
                      'Doğum Tarihi',
                      person.birthDate == null
                          ? '-'
                          : formatDate(person.birthDate!),
                    ),
                    _infoTile(
                      Icons.email,
                      'E-posta',
                      person.email,
                      onTap: () =>
                          _launch(Uri(scheme: 'mailto', path: person.email)),
                    ),
                    _infoTile(
                      Icons.phone,
                      'Telefon',
                      person.phone,
                      onTap: () =>
                          _launch(Uri(scheme: 'tel', path: person.phone)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _edit(person),
                    icon: const Icon(Icons.edit),
                    label: const Text('Düzenle'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => _confirmDelete(person),
                    icon: const Icon(Icons.delete),
                    label: const Text('Kişiyi Sil'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  
  Widget _infoTile(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      trailing: onTap == null ? null : const Icon(Icons.open_in_new),
      onTap: onTap,
    );
  }
}
