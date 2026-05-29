// lib/models/settings_model.dart

/// Modèle de configuration unique de l'application
/// Correspond à la table "settings" — une seule ligne
class SettingsModel {
  final int? id;
  final String email;
  final String loginPasswordHash; // mot de passe de connexion hashé SHA-256
  final String parentalPinHash;   // PIN de déverrouillage hashé SHA-256

  SettingsModel({
    this.id,
    required this.email,
    required this.loginPasswordHash,
    required this.parentalPinHash,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'email': email,
        'loginPasswordHash': loginPasswordHash,
        'parentalPinHash': parentalPinHash,
      };

  factory SettingsModel.fromMap(Map<String, dynamic> map) => SettingsModel(
        id: map['id'],
        email: map['email'],
        loginPasswordHash: map['loginPasswordHash'],
        parentalPinHash: map['parentalPinHash'],
      );

  SettingsModel copyWith({
    int? id,
    String? email,
    String? loginPasswordHash,
    String? parentalPinHash,
  }) =>
      SettingsModel(
        id: id ?? this.id,
        email: email ?? this.email,
        loginPasswordHash: loginPasswordHash ?? this.loginPasswordHash,
        parentalPinHash: parentalPinHash ?? this.parentalPinHash,
      );
}
