
class Person {//kisi bilgileri
  final int? id; 
  final String fullName;
  final String department;
  final String? photoUrl; // "?" = boş (null) olabilir.
  final String? birthPlace;
  final DateTime? birthDate;
  final String email;
  final String phone;

  const Person({//yeni bir person nesnesi olusturmak icin kullanilir
    this.id,
    required this.fullName,
    required this.department,
    this.photoUrl,
    this.birthPlace,
    this.birthDate,
    required this.email,
    required this.phone,
  });

  
  factory Person.fromJson(Map<String, dynamic> json) {// JSON (Map) -> Person. Sunucudan gelen veriyi modele baglar.
    return Person(//gelen bilgileri alip person nesnesi olusturur
      id: json['id'] as int?,
      fullName: json['fullName'] as String,
      department: json['department'] as String,
      photoUrl: json['photoUrl'] as String?,
      birthPlace: json['birthPlace'] as String?,
      birthDate: json['birthDate'] == null
          ? null
          : DateTime.parse(json['birthDate'] as String),
      email: json['email'] as String,
      phone: json['phone'] as String,
    );
  }

  
  Map<String, dynamic> toJson() {//person nesnesini uygun yapiya donusturmek
    return {
      'fullName': fullName,//ekler
      'department': department,
      'photoUrl': photoUrl,
      'birthPlace': birthPlace,

      'birthDate': birthDate?.toIso8601String().substring(0, 10),
      'email': email,
      'phone': phone,
    };
  }
}
