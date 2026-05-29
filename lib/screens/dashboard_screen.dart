// lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:installed_apps/app_info.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/app_lock_viewmodel.dart';
import '../utils/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<AppLockViewModel>();
      await vm.init();
      await vm.loadApps();
      // Démarre le service de surveillance si permission ok
      if (vm.hasOverlayPermission) {
        await vm.startService();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AppLockViewModel>();
    final authVM = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ParentGuard'),
        actions: [
          // Badge service actif
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(child: _ServiceBadge(running: vm.serviceRunning)),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings)
                .then((_) => vm.refreshPermissions()),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () async {
                  await authVM.logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, AppRoutes.login);
                  }
                },
                child: const Row(children: [
                  Icon(Icons.logout, color: AppTheme.danger, size: 20),
                  SizedBox(width: 8),
                  Text('Déconnexion',
                      style: TextStyle(color: AppTheme.danger)),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: Column(children: [
        // Banner stats
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          decoration: const BoxDecoration(
            color: AppTheme.primary,
            borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          child: Column(children: [
            Row(children: [
              Expanded(child: _StatCard(
                label: 'Applications',
                value: '${vm.installedList.length}',
                icon: Icons.apps,
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(
                label: 'Verrouillées',
                value: '${vm.lockedCount}',
                icon: Icons.lock,
                color: vm.lockedCount > 0 ? AppTheme.warning : Colors.white,
              )),
            ]),

            // Alerte permission overlay
            if (!vm.hasOverlayPermission) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  await vm.requestOverlayPermission();
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppTheme.warning.withOpacity(0.5)),
                  ),
                  child: const Row(children: [
                    Icon(Icons.warning_amber,
                        color: AppTheme.warning, size: 18),
                    SizedBox(width: 8),
                    Expanded(child: Text(
                      '⚠️ Permission "Afficher par-dessus" requise — Appuyer pour activer',
                      style: TextStyle(
                          color: Colors.white, fontSize: 12),
                    )),
                  ]),
                ),
              ),
            ],
          ]),
        ),

        // Barre de recherche
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Rechercher une application...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        vm.setSearchQuery('');
                      },
                    )
                  : null,
            ),
            onChanged: vm.setSearchQuery,
          ),
        ),
        const SizedBox(height: 8),

        // Liste des applications
        Expanded(
          child: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : vm.installedList.isEmpty
                  ? Center(child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.apps, size: 64,
                            color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text('Aucune application trouvée',
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16)),
                      ],
                    ))
                  : RefreshIndicator(
                      onRefresh: vm.loadApps,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        itemCount: vm.installedList.length,
                        itemBuilder: (context, i) {
                          final app = vm.installedList[i];
                          return _AppTile(app: app, vm: vm);
                        },
                      ),
                    ),
        ),
      ]),
    );
  }
}

// ─── Tuile application ──────────────────────────────────────────

class _AppTile extends StatelessWidget {
  final AppInfo app;
  final AppLockViewModel vm;
  const _AppTile({required this.app, required this.vm});

  @override
  Widget build(BuildContext context) {
    final pkg = app.packageName ?? '';
    final locked = vm.isLocked(pkg);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: app.icon != null
              ? Image.memory(app.icon!,
                  width: 44, height: 44, fit: BoxFit.cover)
              : Container(
                  width: 44, height: 44,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.android, color: Colors.grey),
                ),
        ),
        title: Text(app.name ?? pkg,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(pkg,
            style: TextStyle(
                fontSize: 11, color: Colors.grey.shade500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        trailing: _LockButton(
          isLocked: locked,
          onTap: () => vm.toggleLock(pkg, app.name ?? pkg),
        ),
      ),
    );
  }
}

class _LockButton extends StatelessWidget {
  final bool isLocked;
  final VoidCallback onTap;
  const _LockButton({required this.isLocked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isLocked
              ? AppTheme.locked.withOpacity(0.1)
              : AppTheme.unlocked.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isLocked ? AppTheme.locked : AppTheme.unlocked,
            width: 1.2,
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            isLocked ? Icons.lock : Icons.lock_open,
            size: 14,
            color: isLocked ? AppTheme.locked : AppTheme.unlocked,
          ),
          const SizedBox(width: 5),
          Text(
            isLocked ? 'Verrouillée' : 'Libre',
            style: TextStyle(
              color: isLocked ? AppTheme.locked : AppTheme.unlocked,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Widgets helper ─────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  const _StatCard({required this.label, required this.value,
      required this.icon, this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Icon(icon, color: color ?? Colors.white, size: 22),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: TextStyle(
                    color: color ?? Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11)),
          ]),
        ]),
      );
}

class _ServiceBadge extends StatelessWidget {
  final bool running;
  const _ServiceBadge({required this.running});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: running
              ? AppTheme.success.withOpacity(0.2)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 7, height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: running ? AppTheme.success : Colors.white54,
            ),
          ),
          const SizedBox(width: 5),
          Text(running ? 'Actif' : 'Inactif',
              style: const TextStyle(
                  color: Colors.white, fontSize: 12)),
        ]),
      );
}
