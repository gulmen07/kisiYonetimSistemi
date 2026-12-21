import 'package:flutter_test/flutter_test.dart';
import 'package:kisi_rehberi/models/person.dart';
import 'package:kisi_rehberi/utils/format.dart';

void main() {
  test('Person.fromJson sunucu JSON\'unu modele çevirir', () {
    final person = Person.fromJson({
      'id': 104,
      'fullName': 'Ahmet Yılmaz',
      'department': 'Yazılım Geliştirme',
      'photoUrl': 'https://cdn.site/p/104.png',
      'birthPlace': 'Adana',
      'birthDate': '1994-04-12',
      'email': 'ahmet.yilmaz@sirket.com',
      'phone': '+905550123456',
    });

    expect(person.id, 104);
    expect(person.fullName, 'Ahmet Yılmaz');
    expect(person.birthDate, DateTime(1994, 4, 12));
  });

  test(
    'Person.toJson tarihi yyyy-MM-dd olarak, boş alanları null olarak yazar',
    () {
      final json = Person(
        fullName: 'Ayşe Kaya',
        department: 'İnsan Kaynakları',
        birthDate: DateTime(1991, 9, 3),
        email: 'ayse@sirket.com',
        phone: '+905551112233',
      ).toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['birthDate'], '1991-09-03');
      expect(json['photoUrl'], isNull);
    },
  );

  test('formatDate gün.ay.yıl biçiminde yazar', () {
    expect(formatDate(DateTime(1994, 4, 12)), '12.04.1994');
  });
}
