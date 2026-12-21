import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/person.dart';


const String apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:5000',//emilatorun baglanacagi varsayilan backen adres
);


class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService { //sunucuyla iletisim kuran sinif
  static const Duration _timeout = Duration(seconds: 10);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  
  Future<List<Person>> getPersons() async {//sunucudan kisi listesini getiren metot
    final response = await _send(http.get(_url('/api/persons')));
    _checkStatus(response, 200);
    final List<dynamic> list = _decode(response);
    return list
        .map((item) => Person.fromJson(item as Map<String, dynamic>))
        .toList();//sonuclari kisi listesi olarak dondurur
  }

  Future<Person> getPerson(int id) async { //ID numarasi verilen kisiyi getirme
    final response = await _send(http.get(_url('/api/persons/$id')));//belirlenen kisinin bilgilerini backend den ister
    _checkStatus(response, 200);//basarili  olup olmadigini kontrol eder
    return Person.fromJson(_decode(response) as Map<String, dynamic>);
  }

  
  Future<void> createPerson(Person person) async {//yeni kisi ekleyen metod 
    final response = await _send(
      http.post(
        _url('/api/persons'),//kisi ekleme adresini belirler
        headers: _jsonHeaders,
        body: jsonEncode(person.toJson()),
      ),
    );
    _checkStatus(response, 201);
  }

  
  Future<void> updatePerson(Person person) async {// mevcur kisiyi gunceller
    final response = await _send(
      http.put(
        _url('/api/persons/${person.id}'),//guncellenecek kisinin id sini adrese ekler
        headers: _jsonHeaders,
        body: jsonEncode(person.toJson()),
      ),
    );
    _checkStatus(response, 204);
  }

 
  Future<void> deletePerson(int id) async {//kisiyi silen metottur
    final response = await _send(http.delete(_url('/api/persons/$id')));//backende kisinin idsiyle delete istegi gonderir
    _checkStatus(response, 204);
  }



  Uri _url(String path) => Uri.parse('$apiBaseUrl$path');

 
  dynamic _decode(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  
  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      return await request.timeout(_timeout);
    } on TimeoutException {
      throw ApiException('Sunucu yanıt vermedi. ($apiBaseUrl)');
    } on http.ClientException {
      throw ApiException(
        'Sunucuya bağlanılamadı. API çalışıyor mu? ($apiBaseUrl)',
      );
    }
  }

 
  void _checkStatus(http.Response response, int expected) {
    if (response.statusCode == expected) {
      return;
    }
    if (response.statusCode == 400) {
      throw ApiException('Gönderilen bilgiler geçersiz (400).');
    }
    if (response.statusCode == 404) {
      throw ApiException('Kişi bulunamadı (404).');
    }
    throw ApiException('Sunucu hatası (${response.statusCode}).');
  }
}
