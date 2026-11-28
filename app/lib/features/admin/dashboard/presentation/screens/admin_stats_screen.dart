import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/di/injection.dart';
import '../../domain/models/admin_stats.dart';
import '../../domain/repositories/admin_dashboard_repository.dart';
import '../../../presentation/widgets/admin_shared_widgets.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  final _repository = getIt<AdminDashboardRepository>();
  AdminStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final res = await _repository.getStats();
    if (mounted) {
      setState(() {
        _isLoading = false;
        _stats = res.dataOrNull;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminShellScaffold(
      currentIndex: 6, // Statistiques
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistiques & Analyses Détaillées',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.adminIndigo),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Indicateurs clés de performance de FasoSkills',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                )),
                IconButton.filledTonal(
                  onPressed: _loadStats,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Actualiser',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _stats == null
                      ? const Center(
                          child: Text('Erreur de chargement des statistiques'))
                      : ListView(
                          children: [
                            // 1. Métriques Clés
                            _ResponsiveMetrics(
                              cards: [
                                _metricCard(
                                  title: 'Total Utilisateurs',
                                  value: _stats!.users.total.toString(),
                                  subtitle:
                                      '${_stats!.users.clients} clients • ${_stats!.users.artisans} artisans',
                                  icon: Icons.people_rounded,
                                  color: Colors.blue,
                                ),
                                _metricCard(
                                  title: 'Artisans Vérifiés',
                                  value: _stats!.artisans.verified.toString(),
                                  subtitle:
                                      '${_stats!.artisans.pending} en attente',
                                  icon: Icons.verified_user_rounded,
                                  color: Colors.green,
                                ),
                                _metricCard(
                                  title: 'Demandes Terminées',
                                  value: _stats!.requests.completed.toString(),
                                  subtitle:
                                      '${_stats!.requests.total} demandes au total',
                                  icon: Icons.task_alt_rounded,
                                  color: Colors.purple,
                                ),
                                _metricCard(
                                  title: 'Volume Devis Acceptés',
                                  value:
                                      '${AdminFormatters.formatCompactFcfa(_stats!.quotes.totalAcceptedAmount)} FCFA',
                                  subtitle:
                                      '${_stats!.quotes.accepted} devis validés',
                                  icon: Icons.payments_rounded,
                                  color: AppTheme.adminOrange,
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // 2. Répartition par Ville
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: AppTheme.adminCardBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Répartition des Artisans par Ville',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16),
                                  ),
                                  const SizedBox(height: 16),
                                  ..._stats!.charts.artisansByCity.map(
                                    (c) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6.0),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 140,
                                            child: Text(c.city,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                          ),
                                          Expanded(
                                            child: LinearProgressIndicator(
                                              value: _stats!.artisans.total > 0
                                                  ? c.count /
                                                      _stats!.artisans.total
                                                  : 0,
                                              backgroundColor:
                                                  Colors.grey.shade100,
                                              color: AppTheme.adminIndigo,
                                              minHeight: 8,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                              '${c.count} (${c.verifiedCount} vérifiés)'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.adminCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 16),
          Text(value,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Four metric cards: one row on wide screens, a 2 x 2 grid on phones.
class _ResponsiveMetrics extends StatelessWidget {
  final List<Widget> cards;
  const _ResponsiveMetrics({required this.cards});

  Widget _row(List<Widget> items) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(child: items[i]),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 700) return _row(cards);
    return Column(
      children: [
        _row(cards.sublist(0, 2)),
        const SizedBox(height: 16),
        _row(cards.sublist(2)),
      ],
    );
  }
}
