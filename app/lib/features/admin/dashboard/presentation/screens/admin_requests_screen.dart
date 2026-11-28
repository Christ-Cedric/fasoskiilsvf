import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/models/admin_extended_models.dart';
import '../../domain/repositories/admin_extended_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen> {
  final _repository = getIt<AdminExtendedRepository>();
  List<AdminRequestItem> _requests = [];
  bool _isLoading = true;
  String _selectedStatus = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    final res = await _repository.getRequests(
      status: _selectedStatus.isEmpty ? null : _selectedStatus,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _requests = res.dataOrNull ?? [];
      });
    }
  }

  Future<void> _changeStatus(AdminRequestItem req, String newStatus) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le statut de la demande ?'),
        content: Text('Passer le statut de "${req.title}" à "$newStatus" ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final res = await _repository.updateRequestStatus(req.id, newStatus);
    if (mounted) {
      if (res.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Statut mis à jour'),
              backgroundColor: AppTheme.adminSuccess),
        );
        _loadRequests();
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
      currentIndex: 4, // Demandes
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
                      'Gestion des Demandes de Services',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total : ${_requests.length} demande(s)',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                )),
                IconButton.filledTonal(
                  onPressed: _loadRequests,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Actualiser',
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Filtres
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.adminCardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Rechercher par titre de demande...',
                        prefixIcon: Icon(Icons.search_rounded, size: 20),
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                      ),
                      onSubmitted: (_) => _loadRequests(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _selectedStatus,
                    items: const [
                      DropdownMenuItem(
                          value: '', child: Text('Tous les statuts')),
                      DropdownMenuItem(
                          value: 'pending', child: Text('En attente')),
                      DropdownMenuItem(
                          value: 'accepted', child: Text('Acceptée')),
                      DropdownMenuItem(
                          value: 'in_progress', child: Text('En cours')),
                      DropdownMenuItem(
                          value: 'completed', child: Text('Terminée')),
                      DropdownMenuItem(
                          value: 'cancelled', child: Text('Annulée')),
                    ],
                    onChanged: (v) {
                      setState(() => _selectedStatus = v ?? '');
                      _loadRequests();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Liste
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _requests.isEmpty
                      ? const Center(child: Text('Aucune demande trouvée'))
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.adminCardBorder),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListView.separated(
                              itemCount: _requests.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (ctx, i) {
                                final r = _requests[i];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          r.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _statusColor(r.status)
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          r.status.toUpperCase(),
                                          style: TextStyle(
                                            color: _statusColor(r.status),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      'Client : ${r.clientName ?? 'Anonyme'} (${r.clientEmail ?? ''}) • Métier : ${r.categoryName ?? 'Général'} • Ville : ${r.city}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary),
                                    ),
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    tooltip: 'Changer le statut',
                                    icon: const Icon(Icons.more_vert_rounded),
                                    onSelected: (s) => _changeStatus(r, s),
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(
                                          value: 'pending',
                                          child: Text('En attente')),
                                      const PopupMenuItem(
                                          value: 'in_progress',
                                          child: Text('En cours')),
                                      const PopupMenuItem(
                                          value: 'completed',
                                          child: Text('Terminée')),
                                      const PopupMenuItem(
                                          value: 'cancelled',
                                          child: Text('Annuler')),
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

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
      case 'accepted':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
