// lib/models/locked_app_model.dart

/// Modèle d'une application verrouillée
/// Correspond à la table "locked_apps"
class LockedAppModel {
  final int? id;
  final String appName;      // nom affiché
  final String packageName;  // identifiant unique Android ex: com.zhiliaoapp.musically
  final bool isLocked;

  LockedAppModel({
    this.id,
    required this.appName,
    required this.packageName,
    required this.isLocked,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'appName': appName,
        'packageName': packageName,
        'isLocked': isLocked ? 1 : 0,
      };

  factory LockedAppModel.fromMap(Map<String, dynamic> map) => LockedAppModel(
        id: map['id'],
        appName: map['appName'],
        packageName: map['packageName'],
        isLocked: map['isLocked'] == 1,
      );

  LockedAppModel copyWith({
    int? id,
    String? appName,
    String? packageName,
    bool? isLocked,
  }) =>
      LockedAppModel(
        id: id ?? this.id,
        appName: appName ?? this.appName,
        packageName: packageName ?? this.packageName,
        isLocked: isLocked ?? this.isLocked,
      );
}
