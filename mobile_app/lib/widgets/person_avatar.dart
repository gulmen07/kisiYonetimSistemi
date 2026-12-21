import 'package:flutter/material.dart';

//kisinin profil fotografini gostermek yoksa bas harfi
class PersonAvatar extends StatelessWidget {
  final String? photoUrl;//fotograf adresi tutar
  final String name;
  final double radius;

  const PersonAvatar({
    super.key,
    required this.photoUrl,
    required this.name,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;

    return CircleAvatar(//yuvarlak fotograf olusturur
      radius: radius,
     
      backgroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,//adres varsa internetten yukler
      
      onBackgroundImageError: hasPhoto ? (_, _) {} : null,
      child: hasPhoto
          ? null
          : Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),//foto yoksa ismin ilk harfi gosterilir
              style: TextStyle(fontSize: radius * 0.8),
            ),
    );
  }
}
