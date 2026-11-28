import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/models/admin_extended_models.dart';
import '../../domain/repositories/admin_extended_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminAdministratorsScreen extends StatefulWidget {
  const AdminAdministratorsScreen({super.key});

  @override
  State<AdminAdministratorsScreen> createState() =>
      _AdminAdministratorsScreenState();
}

class _AdminAdministratorsScreenState extends State<AdminAdministratorsScreen> {
  final _repository = getIt<AdminExtendedRepository>();
  List<AdminUser> _admins = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAdmins();
  }

  Future<void> _loadAdmins() async {
    setState(() => _isLoading = true);
    final res = await _repository.getAdministrators();
    if (mounted) {
      setState(() {
        _isLoading = false;
        _admins = res.dataOrNull ?? [];
      });
    }
  }

  void _showCreateAdminDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String selectedRole = 'MODERATOR';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Créer un nouvel administrateur'),
          content: SizedBox(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Nom et prénom', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Adresse email', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe provisoire (min 6 car.)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(
                      labelText: 'Rôle d\'administration',
                      border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(
                        value: 'ADMIN',
                        child: Text('ADMIN - Gestion générale')),
                    DropdownMenuItem(
                        value: 'MODERATOR',
                        child: Text('MODERATOR - Gestion artisans & litiges')),
                    DropdownMenuItem(
                        value: 'SUPPORT',
                        child: Text('SUPPORT - Traitement & assistance')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedRole = v ?? 'MODERATOR'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Annuler')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.adminIndigo,
                  foregroundColor: Colors.white),
              onPressed: () async {
                if (nameCtrl.text.isEmpty ||
                    emailCtrl.text.isEmpty ||
                    passCtrl.text.length < 6) {
                  return;
                }
                Navigator.pop(ctx);
                final res = await _repository.createAdministrator(
                  fullName: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passCtrl.text,
                  adminRole: selectedRole,
                );
                if (!mounted) return;
                if (res.isSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Administrateur créé avec succès'),
                        backgroundColor: AppTheme.adminSuccess),
                  );
                  _loadAdmins();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(res.failureOrNull?.message ?? 'Erreur'),
                        backgroundColor: AppTheme.adminDanger),
                  );
                }
              },
              child: const Text('Créer le compte'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAdmin(AdminUser admin) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l\'administrateur ?'),
        content: Text(
            'Voulez-vous supprimer définitivement ${admin.fullName} (${admin.email}) ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.adminDanger,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final res = await _repository.deleteAdministrator(admin.id);
    if (mounted) {
      if (res.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Administrateur supprimé'),
              backgroundColor: AppTheme.adminSuccess),
        );
        _loadAdmins();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(res.failureOrNull?.message ?? 'Erreur'),
              backgroundColor: AppTheme.adminDanger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminShellScaffold(
      currentIndex: 7, // Administrateurs
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gestion des Administrateurs (RBAC)',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Équipe d\'administration : ${_admins.length} membre(s)',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.adminIndigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.person_add_rounded, size: 18),
                  label: const Text('Nouvel administrateur'),
                  onPressed: _showCreateAdminDialog,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Liste des administrateurs
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.adminCardBorder),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ListView.separated(
                          itemCount: _admins.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (ctx, i) {
                            final a = _admins[i];
                            final isSuper = a.adminRole == 'SUPER_ADMIN';
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              leading: CircleAvatar(
                                backgroundColor: isSuper
                                    ? AppTheme.adminOrange
                                    : AppTheme.adminIndigo,
                                child: Icon(
                                  isSuper
                                      ? Icons.shield_rounded
                                      : Icons.admin_panel_settings_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              title: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(a.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (isSuper
                                              ? Colors.amber
                                              : Colors.indigo)
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      a.adminRole ?? 'ADMIN',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isSuper
                                            ? Colors.amber.shade900
                                            : Colors.indigo,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                '${a.email} • Permissions : ${a.permissions.isEmpty ? 'Toutes (*)' : a.permissions.join(', ')}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary),
                              ),
                              trailing: !isSuper
                                  ? IconButton(
                                      icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.red),
                                      tooltip: 'Supprimer',
                                      onPressed: () => _deleteAdmin(a),
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
