# ParentGuard — Application de contrôle parental Android

Application Flutter de verrouillage d'applications Android par PIN parental.  
Projet de fin d'études (TFC).

---

## 🚀 Installation

### 1. Créer le projet Flutter
```bash
flutter create parentguard
cd parentguard
```

### 2. Remplacer les fichiers
Copier le contenu de ce ZIP dans le projet :
- Remplacer tout le dossier `lib/`
- Remplacer `pubspec.yaml`
- Remplacer `android/app/src/main/AndroidManifest.xml`
- Copier `android/app/src/main/kotlin/com/parentguard/*.kt`
- Copier `android/app/src/main/res/xml/accessibility_service_config.xml`
- Copier `android/app/src/main/res/values/strings.xml`

### 3. Installer les dépendances
```bash
flutter pub get
```

### 4. Lancer sur Android
```bash
flutter run
```

---

## 📱 Configuration Android requise (après installation)

### Permission Overlay (obligatoire)
```
Paramètres Android
→ Applications
→ ParentGuard
→ Afficher par-dessus d'autres applications
→ Autoriser
```

### Service d'accessibilité (obligatoire)
```
Paramètres Android
→ Accessibilité
→ Applications téléchargées
→ ParentGuard
→ Activer
```

---

## 🔑 Premier lancement

1. **Email** — votre email parent
2. **Mot de passe** — pour accéder au dashboard (min. 6 caractères)
3. **PIN parental** — pour déverrouiller les apps (4 à 6 chiffres)

> ⚠️ Le mot de passe et le PIN doivent être **différents**

---

## 🗂️ Architecture

```
lib/
├── models/
│   ├── settings_model.dart      # Config utilisateur (email, hashes)
│   └── locked_app_model.dart    # Applications verrouillées
├── services/
│   ├── database_service.dart    # SQLite — 2 tables
│   ├── auth_service.dart        # SHA-256, login, register
│   ├── installed_apps_service.dart  # Liste apps Android
│   ├── app_lock_service.dart    # Surveillance + overlay
│   ├── overlay_service.dart     # Gestion permission overlay
│   └── foreground_service.dart  # Service arrière-plan
├── viewmodels/
│   ├── auth_viewmodel.dart      # MVVM Auth
│   └── app_lock_viewmodel.dart  # MVVM Dashboard
├── screens/
│   ├── splash_screen.dart
│   ├── register_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── settings_screen.dart
│   └── lock_overlay_screen.dart
├── utils/
│   └── app_theme.dart           # Thème + routes
└── main.dart

android/app/src/main/kotlin/com/parentguard/
├── MainActivity.kt              # MethodChannel Flutter ↔ Kotlin
├── AppAccessibilityService.kt   # Détection app en premier plan
└── BootReceiver.kt              # Redémarrage auto après reboot
```

---

## 🗃️ Base de données SQLite

```sql
-- Configuration unique
CREATE TABLE settings (
  id INTEGER PRIMARY KEY,
  email TEXT,
  loginPasswordHash TEXT,   -- SHA-256
  parentalPinHash TEXT      -- SHA-256
);

-- Applications verrouillées
CREATE TABLE locked_apps (
  id INTEGER PRIMARY KEY,
  appName TEXT,
  packageName TEXT UNIQUE,
  isLocked INTEGER           -- 0 = libre, 1 = verrouillée
);
```

---

## 🔒 Fonctionnement du verrouillage

```
1. Service AccessibilityService détecte l'app ouverte
2. Flutter interroge Kotlin via MethodChannel (toutes les 2s)
3. Si packageName ∈ locked_apps WHERE isLocked = 1 :
   → Affiche l'overlay plein écran
   → Demande le PIN parental
4. PIN correct → accès autorisé, overlay fermé
5. PIN incorrect → overlay reste affiché
```

---

## 🔐 Sécurité

- Mots de passe hashés SHA-256 (jamais en clair)
- PIN parental hashé SHA-256
- Stockage 100% local (pas de cloud, pas de Firebase)
- Mot de passe ≠ PIN (validation au register)

---

## 📦 Dépendances principales

| Package | Usage |
|---|---|
| `sqflite` | Stockage local SQLite |
| `provider` | State management MVVM |
| `crypto` | Hashage SHA-256 |
| `installed_apps` | Liste des apps Android |
| `flutter_overlay_window` | Overlay de verrouillage |
| `flutter_foreground_task` | Service arrière-plan |
| `permission_handler` | Gestion permissions |
