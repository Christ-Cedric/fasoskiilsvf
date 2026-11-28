import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/models/admin_extended_models.dart';
import '../../domain/repositories/admin_extended_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _repository = getIt<AdminExtendedRepository>();
  List<AdminUser> _users = [];
  bool _isLoading = true;
  String _selectedRole = '';
  String _selectedStatus = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final res = await _repository.getUsers(
      role: _selectedRole.isEmpty ? null : _selectedRole,
      status: _selectedStatus.isEmpty ? null : _selectedStatus,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _users = res.dataOrNull ?? [];
      });
    }
  }

  Future<void> _toggleSuspend(AdminUser user) async {
    final willSuspend = !user.isSuspended;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(willSuspend
            ? 'Suspendre l\'utilisateur ?'
            : 'Réactiver l\'utilisateur ?'),
        content: Text(
          willSuspend
              ? 'L\'utilisateur ${user.fullName} (${user.email}) ne pourra plus se connecter à la plateforme.'
              : 'L\'accès de ${user.fullName} sera restauré.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  willSuspend ? AppTheme.adminDanger : AppTheme.adminSuccess,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(willSuspend ? 'Suspendre' : 'Réactiver'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final res = await _repository.suspendUser(
      user.id,
      suspended: willSuspend,
      reason: willSuspend ? 'Action manuelle administrateur' : null,
    );

    if (mounted) {
      if (res.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                willSuspend ? 'Utilisateur suspendu' : 'Utilisateur réactivé'),
            backgroundColor: AppTheme.adminSuccess,
          ),
        );
        _loadUsers();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.failureOrNull?.message ?? 'Erreur'),
            backgroundColor: AppTheme.adminDanger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminShellScaffold(
      currentIndex: 1, // Utilisateurs
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gestion des Utilisateurs',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total : ${_users.length} utilisateur(s) chargé(s)',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                )),
                IconButton.filledTonal(
                  onPressed: _loadUsers,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Actualiser',
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Barre de filtres et recherche
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.adminCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher par nom, email ou téléphone...',
                      prefixIcon: Icon(Icons.search_rounded, size: 20),
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                    ),
                    onSubmitted: (_) => _loadUsers(),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    children: [
                      DropdownButton<String>(
                        value: _selectedRole,
                        items: const [
                          DropdownMenuItem(
                              value: '', child: Text('Tous les rôles')),
                          DropdownMenuItem(
                              value: 'client', child: Text('Clients')),
                          DropdownMenuItem(
                              value: 'artisan', child: Text('Artisans')),
                          DropdownMenuItem(
                              value: 'admin', child: Text('Administrateurs')),
                        ],
                        onChanged: (v) {
                          setState(() => _selectedRole = v ?? '');
                          _loadUsers();
                        },
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _selectedStatus,
                        items: const [
                          DropdownMenuItem(
                              value: '', child: Text('Tous les statuts')),
                          DropdownMenuItem(
                              value: 'active', child: Text('Actifs')),
                          DropdownMenuItem(
                              value: 'suspended', child: Text('Suspendus')),
                        ],
                        onChanged: (v) {
                          setState(() => _selectedStatus = v ?? '');
                          _loadUsers();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Table des utilisateurs
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _users.isEmpty
                      ? const Center(child: Text('Aucun utilisateur trouvé'))
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.adminCardBorder),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListView.separated(
                              itemCount: _users.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (ctx, i) {
                                final u = _users[i];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 8),
                                  leading: CircleAvatar(
                                    backgroundColor: u.role == 'artisan'
                                        ? const Color(0xFF10B981)
                                        : u.role == 'admin'
                                            ? AppTheme.adminOrange
                                            : AppTheme.adminIndigo,
                                    child: Text(
                                      AdminFormatters.initials(u.fullName),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  title: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(u.fullName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: (u.role == 'artisan'
                                                  ? Colors.teal
                                                  : Colors.blue)
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          u.role.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: u.role == 'artisan'
                                                ? Colors.teal
                                                : Colors.blue,
                                          ),
                                        ),
                                      ),
                                      if (u.isSuspended) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.red
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'SUSPENDU',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  subtitle: Text(
                                      '${u.email}${u.phone != null ? ' • ${u.phone}' : ''}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (u.adminRole != 'SUPER_ADMIN')
                                        IconButton(
                                          icon: Icon(
                                            u.isSuspended
                                                ? Icons.lock_open_rounded
                                                : Icons.block_rounded,
                                            color: u.isSuspended
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                          tooltip: u.isSuspended
                                              ? 'Réactiver'
                                              : 'Suspendre',
                                          onPressed: () => _toggleSuspend(u),
                                        ),
                                    ],
                                  ),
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
