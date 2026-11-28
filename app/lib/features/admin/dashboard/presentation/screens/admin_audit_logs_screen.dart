import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/models/admin_extended_models.dart';
import '../../domain/repositories/admin_extended_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminAuditLogsScreen extends StatefulWidget {
  const AdminAuditLogsScreen({super.key});

  @override
  State<AdminAuditLogsScreen> createState() => _AdminAuditLogsScreenState();
}

class _AdminAuditLogsScreenState extends State<AdminAuditLogsScreen> {
  final _repository = getIt<AdminExtendedRepository>();
  List<AdminAuditLogItem> _logs = [];
  bool _isLoading = true;
  String _selectedModule = '';

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    final res = await _repository.getAuditLogs(
      module: _selectedModule.isEmpty ? null : _selectedModule,
    );
    if (mounted) {
      setState(() {
        _isLoading = false;
        _logs = res.dataOrNull ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminShellScaffold(
      currentIndex: 8, // Logs d'audit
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
                      'Journal d\'Audit & Traçabilité Administrative',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Événements consignés : ${_logs.length}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                )),
                IconButton.filledTonal(
                  onPressed: _loadLogs,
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
                  const Text('Filtrer par module : ',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _selectedModule,
                    items: const [
                      DropdownMenuItem(
                          value: '', child: Text('Tous les modules')),
                      DropdownMenuItem(
                          value: 'users', child: Text('Utilisateurs')),
                      DropdownMenuItem(
                          value: 'artisans', child: Text('Artisans')),
                      DropdownMenuItem(
                          value: 'requests', child: Text('Demandes')),
                      DropdownMenuItem(
                          value: 'claims', child: Text('Réclamations')),
                      DropdownMenuItem(
                          value: 'administrators',
                          child: Text('Administrateurs')),
                      DropdownMenuItem(
                          value: 'settings', child: Text('Paramètres')),
                    ],
                    onChanged: (v) {
                      setState(() => _selectedModule = v ?? '');
                      _loadLogs();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Table des logs
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _logs.isEmpty
                      ? const Center(
                          child: Text('Aucun log d\'audit pour le moment'))
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.adminCardBorder),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListView.separated(
                              itemCount: _logs.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (ctx, i) {
                                final log = _logs[i];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 8),
                                  leading: CircleAvatar(
                                    backgroundColor: log.status == 'SUCCESS'
                                        ? Colors.blue.shade50
                                        : Colors.red.shade50,
                                    child: Icon(
                                      log.status == 'SUCCESS'
                                          ? Icons.history_edu_rounded
                                          : Icons.warning_rounded,
                                      color: log.status == 'SUCCESS'
                                          ? AppTheme.adminIndigo
                                          : Colors.red,
                                      size: 20,
                                    ),
                                  ),
                                  title: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(log.actorName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(log.actorRole,
                                            style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                      SizedBox(
                                        width: double.infinity,
                                        child: Text(
                                          log.description,
                                          style: const TextStyle(fontSize: 13),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                    'Module : ${log.module} • Action : ${log.action}${log.ip != null ? ' • IP : ${log.ip}' : ''} • Date : ${AdminFormatters.formatDate(log.createdAt)}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textSecondary),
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
