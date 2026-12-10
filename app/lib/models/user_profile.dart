import 'package:cloud_firestore/cloud_firestore.dart';

/// Profil du vendeur. Stocké dans Firestore : users/{uid}
/// L'identifiant du document est l'uid Firebase Auth de l'utilisateur.
class UserProfile {
  final String uid;
  final String fullName;
  final String shopName; // nom du commerce / de l'étal
  final String phone;
  final String zone; // zone de vente habituelle (marché, plage…)
  final String email;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.shopName,
    required this.phone,
    required this.zone,
    required this.email,
  });

  /// Prénom pour le message d'accueil du tableau de bord.
  String get firstName => fullName.trim().isEmpty ? 'vendeur' : fullName.trim().split(' ').first;

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserProfile(
      uid: doc.id,
      fullName: data['fullName'] ?? '',
      shopName: data['shopName'] ?? '',
      phone: data['phone'] ?? '',
      zone: data['zone'] ?? '',
      email: data['email'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'shopName': shopName,
        'phone': phone,
        'zone': zone,
        'email': email,
      };
}
