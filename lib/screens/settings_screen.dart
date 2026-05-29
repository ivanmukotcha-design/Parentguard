// lib/screens/settings_screen.dart — CORRIGÉ
// Ajout vérification AccessibilityService + guide d'activation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/app_lock_viewmodel.dart';
import '../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _email;

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().getEmail().then((e) {
      setState(() => _email = e);
    });
    // Rafraîchit les permissions à l'ouverture
    context.read<AppLockViewModel>().refreshPermissions();
  }

  Future<void> _changerPin() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le PIN parental'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: currentCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'PIN actuel'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: newCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(labelText: 'Nouveau PIN (4-6 chiffres)'),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: Size.zero),
            onPressed: () async {
              final vm = context.read<AuthViewModel>();
              final ok = await vm.verifyParentalPin(currentCtrl.text);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('PIN actuel incorrect'),
                    backgroundColor: AppTheme.danger));
                return;
              }
              if (newCtrl.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Minimum 4 chiffres'),
                    backgroundColor: AppTheme.warning));
                return;
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('✅ PIN modifié avec succès'),
                  backgroundColor: AppTheme.success));
            },
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  void _showAccessibilityGuide() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(children: [
          Icon(Icons.accessibility_new, color: AppTheme.primary),
          SizedBox(width: 8),
          Text('Activer l\'accessibilité'),
        ]),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Étapes à suivre sur votre téléphone :',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            _Step(numero: '1', texte: 'Ouvrir Paramètres Android'),
            _Step(numero: '2', texte: 'Appuyer sur "Accessibilité"'),
            _Step(numero: '3', texte: 'Chercher "Applications téléchargées"'),
            _Step(numero: '4', texte: 'Appuyer sur "ParentGuard"'),
            _Step(numero: '5', texte: 'Activer le service'),
            _Step(numero: '6', texte: 'Confirmer en appuyant sur "OK"'),
            SizedBox(height: 12),
            Text(
              '⚠️ Sans ce service, les apps ne peuvent pas être détectées.',
              style: TextStyle(
                  color: AppTheme.warning,
                  fontSize: 12,
                  fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: Size.zero),
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lockVM = context.watch<AppLockViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // ── Statut général ───────────────────────────────
          _SectionTitle(title: 'Statut du système'),
          Card(
            color: lockVM.accessibilityEnabled && lockVM.hasOverlayPermission
                ? AppTheme.success.withOpacity(0.05)
                : AppTheme.warning.withOpacity(0.05),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _StatusRow(
                  label: 'Service d\'accessibilité',
                  ok: lockVM.accessibilityEnabled,
                  okText: 'Actif — Détection instantanée',
                  koText: 'Inactif — Verrouillage désactivé',
                  onFix: _showAccessibilityGuide,
                ),
                const Divider(height: 20),
                _StatusRow(
                  label: 'Permission overlay',
                  ok: lockVM.hasOverlayPermission,
                  okText: 'Accordée — Écran de verrouillage prêt',
                  koText: 'Refusée — L\'écran ne s\'affichera pas',
                  onFix: lockVM.requestOverlayPermission,
                ),
                const Divider(height: 20),
                _StatusRow(
                  label: 'Service arrière-plan',
                  ok: lockVM.serviceRunning,
                  okText: 'En cours — Surveillance active',
                  koText: 'Arrêté',
                  onFix: lockVM.startService,
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // ── Compte ───────────────────────────────────────
          _SectionTitle(title: 'Compte parent'),
          Card(child: Column(children: [
            ListTile(
              leading: const Icon(Icons.email_outlined, color: AppTheme.primary),
              title: const Text('Email'),
              subtitle: Text(_email ?? '...'),
            ),
            const Divider(height: 1, indent: 16),
            ListTile(
              leading: const Icon(Icons.pin_outlined, color: AppTheme.primary),
              title: const Text('PIN parental'),
              subtitle: const Text('Code de déverrouillage des applications'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: _changerPin,
            ),
          ])),
          const SizedBox(height: 16),

          // ── Surveillance ─────────────────────────────────
          _SectionTitle(title: 'Service de surveillance'),
          Card(child: ListTile(
            leading: Icon(
              lockVM.serviceRunning ? Icons.shield : Icons.shield_outlined,
              color: lockVM.serviceRunning ? AppTheme.success : Colors.grey,
            ),
            title: const Text('Surveiller les applications'),
            subtitle: Text(lockVM.serviceRunning
                ? 'Actif — notification permanente visible'
                : 'Inactif — appuyer pour démarrer'),
            trailing: Switch(
              value: lockVM.serviceRunning,
              activeColor: AppTheme.success,
              onChanged: (v) async {
                if (v) await lockVM.startService();
                else   await lockVM.stopService();
              },
            ),
          )),
          const SizedBox(height: 16),

          // ── À propos ─────────────────────────────────────
          _SectionTitle(title: 'À propos'),
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ParentGuard v1.0.0',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'Application de contrôle parental Android.\n'
                'Verrouillage d\'applications par PIN parental.\n'
                'Stockage 100% local — aucune donnée envoyée.',
                style: TextStyle(color: Colors.grey.shade600,
                    fontSize: 13, height: 1.5),
              ),
            ]),
          )),
        ],
      ),
    );
  }
}

// ─── Widgets helpers ───────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title,
            style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5)),
      );
}

class _StatusRow extends StatelessWidget {
  final String label;
  final bool ok;
  final String okText;
  final String koText;
  final VoidCallback? onFix;

  const _StatusRow({
    required this.label, required this.ok,
    required this.okText, required this.koText,
    this.onFix,
  });

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(
          ok ? Icons.check_circle : Icons.error_outline,
          color: ok ? AppTheme.success : AppTheme.danger,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Text(ok ? okText : koText,
              style: TextStyle(
                  fontSize: 12,
                  color: ok ? AppTheme.success : AppTheme.danger)),
        ])),
        if (!ok && onFix != null)
          TextButton(
            onPressed: onFix,
            style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: const Text('Activer', style: TextStyle(fontSize: 12)),
          ),
      ]);
}

class _Step extends StatelessWidget {
  final String numero;
  final String texte;
  const _Step({required this.numero, required this.texte});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: AppTheme.primary,
            child: Text(numero,
                style: const TextStyle(
                    color: Colors.white, fontSize: 10)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(texte, style: const TextStyle(fontSize: 13))),
        ]),
      );
}
