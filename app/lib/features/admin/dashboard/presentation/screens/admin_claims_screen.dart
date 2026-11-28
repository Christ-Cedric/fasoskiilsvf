import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/models/admin_extended_models.dart';
import '../../domain/repositories/admin_extended_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminClaimsScreen extends StatefulWidget {
  const AdminClaimsScreen({super.key});

  @override
  State<AdminClaimsScreen> createState() => _AdminClaimsScreenState();
}

class _AdminClaimsScreenState extends State<AdminClaimsScreen> {
  final _repository = getIt<AdminExtendedRepository>();
  List<AdminClaim> _claims = [];
  bool _isLoading = true;
  String _selectedStatus = '';

  @override
  void initState() {
    super.initState();
    _loadClaims();
  }

  Future<void> _loadClaims() async {
    setState(() => _isLoading = true);
    final res = await _repository.getClaims(
      status: _selectedStatus.isEmpty ? null : _selectedStatus,
    );
    if (mounted) {
      setState(() {
        _isLoading = false;
        _claims = res.dataOrNull ?? [];
      });
    }
  }

  void _showClaimDetails(AdminClaim claim) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Text(claim.claimNumber,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (claim.status == 'RESOLVED'
                          ? Colors.green
                          : Colors.orange)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  claim.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: claim.status == 'RESOLVED'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Objet : ${claim.subject}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(
                      'Demandeur : ${claim.requesterName ?? 'Inconnu'} (${claim.requesterEmail ?? ''})'),
                  if (claim.targetUserName != null)
                    Text('Cible : ${claim.targetUserName}'),
                  const Divider(height: 24),
                  const Text('Description du litige :',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(claim.description),
                  ),
                  const SizedBox(height: 16),
                  const Text('Notes internes :',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  if (claim.internalNotes.isEmpty)
                    const Text('Aucune note interne.',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12))
                  else
                    ...claim.internalNotes.map(
                      (n) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(6)),
                        child: Text('${n.authorName} : ${n.content}',
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: noteController,
                          decoration: const InputDecoration(
                            hintText: 'Ajouter une note interne...',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        icon: const Icon(Icons.send_rounded, size: 18),
                        onPressed: () async {
                          if (noteController.text.trim().isEmpty) return;
                          final text = noteController.text.trim();
                          Navigator.pop(ctx);
                          await _repository.addClaimNote(claim.id, text);
                          if (mounted) _loadClaims();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Fermer')),
            if (claim.status != 'RESOLVED')
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.adminSuccess,
                    foregroundColor: Colors.white),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _repository.updateClaim(
                    claim.id,
                    status: 'RESOLVED',
                    decision: 'Dossier résolu par l\'administrateur',
                  );
                  if (mounted) _loadClaims();
                },
                child: const Text('Clôturer le litige'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminShellScaffold(
      currentIndex: 5, // Réclamations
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
                      'Gestion des Réclamations & Litiges',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dossiers : ${_claims.length}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                )),
                IconButton.filledTonal(
                  onPressed: _loadClaims,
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
                  const Text('Statut : ',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _selectedStatus,
                    items: const [
                      DropdownMenuItem(
                          value: '', child: Text('Tous les statuts')),
                      DropdownMenuItem(value: 'OPEN', child: Text('Ouvert')),
                      DropdownMenuItem(
                          value: 'IN_PROGRESS', child: Text('En cours')),
                      DropdownMenuItem(
                          value: 'RESOLVED', child: Text('Résolu')),
                      DropdownMenuItem(
                          value: 'REJECTED', child: Text('Rejeté')),
                    ],
                    onChanged: (v) {
                      setState(() => _selectedStatus = v ?? '');
                      _loadClaims();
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
                  : _claims.isEmpty
                      ? const Center(
                          child: Text('Aucune réclamation enregistrée'))
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.adminCardBorder),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListView.separated(
                              itemCount: _claims.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (ctx, i) {
                                final c = _claims[i];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                  title: Row(
                                    children: [
                                      Text(c.claimNumber,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                          child: Text(c.subject,
                                              overflow: TextOverflow.ellipsis)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: (c.status == 'RESOLVED'
                                                  ? Colors.green
                                                  : Colors.orange)
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          c.status,
                                          style: TextStyle(
                                            color: c.status == 'RESOLVED'
                                                ? Colors.green
                                                : Colors.orange,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                    'Par : ${c.requesterName ?? 'Inconnu'} • Priorité : ${c.priority} • Notes : ${c.internalNotes.length}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary),
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () => _showClaimDetails(c),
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
