import 'package:flutter/material.dart';

import '../models/person.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import '../widgets/person_avatar.dart';

/// Ekleme ve duzenleme icin ortak form.

class PersonFormPage extends StatefulWidget {
  final Person? person;//duzenlenecek kisiyi tutar

  const PersonFormPage({super.key, this.person});//formun kurucu metot

  @override
  State<PersonFormPage> createState() => _PersonFormPageState();
}

class _PersonFormPageState extends State<PersonFormPage> {
  
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  late final TextEditingController _nameController;
  late final TextEditingController _departmentController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _birthPlaceController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  DateTime? _birthDate;
  bool _saving = false;

  bool get _isEdit => widget.person != null;

  @override
  void initState() {
    super.initState();
  
    final p = widget.person;
    _nameController = TextEditingController(text: p?.fullName);
    _departmentController = TextEditingController(text: p?.department);
    _photoUrlController = TextEditingController(text: p?.photoUrl);
    _birthPlaceController = TextEditingController(text: p?.birthPlace);
    _emailController = TextEditingController(text: p?.email);
    _phoneController = TextEditingController(text: p?.phone);
    _birthDate = p?.birthDate;
    _birthDateController = TextEditingController(
      text: _birthDate == null ? '' : formatDate(_birthDate!),
    );
  }

  @override
  void dispose() {
    
    _nameController.dispose();
    _departmentController.dispose();
    _photoUrlController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDateController.text = formatDate(picked);
      });
    }
  }

  
    
  Future<void> _save() async {//kaydet butonuna basilinca calisir
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);

    final person = Person(
      id: widget.person?.id,
      fullName: _nameController.text.trim(),
      department: _departmentController.text.trim(),
      photoUrl: _emptyToNull(_photoUrlController.text),
      birthPlace: _emptyToNull(_birthPlaceController.text),
      birthDate: _birthDate,
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
    );

    try {
      if (_isEdit) {
        await _api.updatePerson(person); // PUT
      } else {
        await _api.createPerson(person); // POST
      }
      if (!mounted) return;
      Navigator.pop(
        context,
        true,
      ); 
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  
  String? _emptyToNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  
  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bu alan zorunludur.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-posta zorunludur.';
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(value.trim())) {
      return 'Geçerli bir e-posta girin.';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Telefon zorunludur.';
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10) {
      return 'Telefon en az 10 rakam olmalıdır.';
    }
    return null;
  }

  String? _validatePhotoUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // İsteğe bağlı alan.
    }
    final text = value.trim();
    if (!text.startsWith('http://') && !text.startsWith('https://')) {
      return 'Adres http:// veya https:// ile başlamalıdır.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Kişiyi Düzenle' : 'Yeni Kişi')),
      body: Form(
        key: _formKey,
        // İlk "Kaydet" denemesinden sonra hatalar yazdıkça güncellenir.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: PersonAvatar(
                photoUrl: _emptyToNull(_photoUrlController.text),
                name: _nameController.text,
                radius: 48,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Ad Soyad *',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: _required,
              onChanged: (_) =>
                  setState(() {}), // Avatar'daki baş harf güncellensin.
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _departmentController,
              decoration: const InputDecoration(
                labelText: 'Departman *',
                prefixIcon: Icon(Icons.work),
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _photoUrlController,
              decoration: const InputDecoration(
                labelText: 'Fotoğraf adresi (URL)',
                hintText: 'https://...',
                prefixIcon: Icon(Icons.image),
              ),
              keyboardType: TextInputType.url,
              validator: _validatePhotoUrl,
              onChanged: (_) =>
                  setState(() {}), // Avatar önizlemesi güncellensin.
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _birthPlaceController,
              decoration: const InputDecoration(
                labelText: 'Doğum Yeri',
                prefixIcon: Icon(Icons.place),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _birthDateController,
              readOnly: true, // Klavye açılmaz; tarih takvimden seçilir.
              decoration: const InputDecoration(
                labelText: 'Doğum Tarihi',
                prefixIcon: Icon(Icons.cake),
                suffixIcon: Icon(Icons.calendar_month),
              ),
              onTap: _pickBirthDate,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'E-posta *',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Telefon *',
                hintText: '+905551234567',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: _validatePhone,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isEdit ? 'Değişiklikleri Kaydet' : 'Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
