import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../shared/widgets/client_desktop_shell.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../chat/presentation/bloc/conversations_cubit.dart';
import '../../../notifications/presentation/bloc/notifications_cubit.dart';
import '../../../requests/presentation/bloc/request_bloc.dart';
import '../../../requests/presentation/screens/my_requests_screen.dart';
import '../../domain/models/artisan.dart';
import '../../domain/repositories/artisan_repository.dart';
import '../bloc/artisan_list_bloc.dart';
import 'artisans_screen.dart';

/// Client home: what is happening on my requests, services, best-rated artisans.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _heroController = PageController();
  Timer? _heroTimer;
  int _heroIndex = 0;
  List<Category> _categories = const [];

  static const _heroCards = [
    (
      tag: 'FASOSKILLS',
      title: 'Trouvez votre artisan qualifié',
      desc: 'Plomberie, électricité, menuiserie, maçonnerie...',
      icon: Icons.handyman_rounded,
      colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF2563EB)],
    ),
    (
      tag: 'DEVIS GRATUITS',
      title: 'Comparez avant de choisir',
      desc: 'Publiez une demande, recevez plusieurs devis',
      icon: Icons.receipt_long_rounded,
      colors: [Color(0xFF1E1B4B), Color(0xFF1D4ED8), Color(0xFF3B82F6)],
    ),
    (
      tag: 'CONFIANCE',
      title: 'Des artisans vérifiés et notés',
      desc: 'Chaque avis vient d’une mission terminée',
      icon: Icons.verified_user_rounded,
      colors: [Color(0xFF0B192C), Color(0xFF0284C7), Color(0xFF2563EB)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
    _heroTimer = Timer.periodic(const Duration(milliseconds: 4000), (_) {
      if (!mounted || !_heroController.hasClients) return;
      _heroController.animateToPage((_heroIndex + 1) % _heroCards.length,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic);
    });
  }

  Future<void> _load() async {
    context.read<ArtisanListBloc>().add(const LoadArtisans());
    context.read<RequestBloc>().add(LoadMyRequests());
    final result = await getIt<ArtisanRepository>().getCategories();
    if (mounted) setState(() => _categories = result.dataOrNull ?? _categories);
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isClientDesktop(context)) {
      return _buildDesktop(context);
    }
    final auth = context.watch<AuthBloc>().state;
    final firstName =
        auth is Authenticated ? auth.user.fullName.split(' ').first : '';
    final unread =
        context.select<NotificationsCubit, int>((c) => c.state.unreadCount);

    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: Palette.primary,
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 120),
            children: [
              _header(firstName, unread),
              const SizedBox(height: 14),
              _hero(),
              const SizedBox(height: 12),
              _dots(),
              const SizedBox(height: 20),
              _activeRequests(),
              _services(),
              const SizedBox(height: 22),
              _topArtisans(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(String firstName, int unread) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Palette.primaryDark, Palette.primary]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.handyman_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('FasoSkills',
                  style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: Palette.ink,
                      letterSpacing: -0.5)),
              if (firstName.isNotEmpty)
                Text('Bonjour $firstName',
                    style:
                        const TextStyle(fontSize: 12.5, color: Palette.muted)),
            ]),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push('/notifications'),
            icon: CountBadge(
                count: unread,
                child: const Icon(Icons.notifications_none_rounded,
                    color: Palette.ink, size: 26)),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    return SizedBox(
      height: 170,
      child: PageView.builder(
        controller: _heroController,
        onPageChanged: (i) => setState(() => _heroIndex = i),
        itemCount: _heroCards.length,
        itemBuilder: (context, i) {
          final card = _heroCards[i];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: card.colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                Positioned(
                    right: -10,
                    bottom: -18,
                    child: Icon(card.icon,
                        size: 120,
                        color: Colors.white.withValues(alpha: 0.08))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(card.tag,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4)),
                    ),
                    const SizedBox(height: 10),
                    Text(card.title,
                        maxLines: 2,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            height: 1.2)),
                    const SizedBox(height: 4),
                    Text(card.desc,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 12.5)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _dots() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _heroCards.length,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _heroIndex ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == _heroIndex ? Palette.primary : Palette.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      );

  /// Requests that need the client's attention (quotes to compare, ongoing missions).
  Widget _activeRequests() {
    return BlocBuilder<RequestBloc, RequestState>(
      builder: (context, state) {
        if (state is! RequestLoaded) return const SizedBox.shrink();
        final relevant = state.requests
            .where((r) => (r.isPending && r.quotesCount > 0) || r.isActive)
            .take(2)
            .toList();
        if (relevant.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionTitle('À suivre',
                actionLabel: 'Mes demandes',
                onAction: () => context.go('/requests')),
            const SizedBox(height: 4),
            for (final r in relevant) ...[
              RequestCard(request: r),
              const SizedBox(height: 10)
            ],
          ]),
        );
      },
    );
  }

  Widget _services() {
    if (_categories.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle(
          'Corps de métier',
          actionLabel: 'Explorer tout',
          onAction: () => context.push('/artisans'),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, i) {
            final c = _categories[i];
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/artisans?category=${c.id}'),
                child: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Palette.border)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: const BoxDecoration(
                              color: Palette.primarySoft,
                              shape: BoxShape.circle),
                          child: Icon(categoryIcon(c.icon),
                              color: Palette.primary, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Palette.text)),
                      ]),
                ),
              ),
            );
          },
        ),
      ]),
    );
  }

  Widget _topArtisans() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionTitle('Artisans les mieux notés',
            actionLabel: 'Voir tout',
            onAction: () => context.push('/artisans')),
        const SizedBox(height: 4),
        BlocBuilder<ArtisanListBloc, ArtisanListState>(
          builder: (context, state) {
            if (state is ArtisanListLoading || state is ArtisanListInitial) {
              return const LoadingView();
            }
            if (state is ArtisanListError) {
              return ErrorState(
                  message: state.message,
                  onRetry: () => context
                      .read<ArtisanListBloc>()
                      .add(const LoadArtisans()));
            }
            if (state is! ArtisanListLoaded) {
              return const AppCard(
                  child: Text('Aucun artisan inscrit pour le moment.',
                      style: TextStyle(color: Palette.muted)));
            }
            final List<Artisan> top = state.artisans.take(5).toList();
            return Column(children: [
              for (final a in top) ...[
                ArtisanCard(artisan: a),
                const SizedBox(height: 10)
              ]
            ]);
          },
        ),
      ]),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    final requestState = context.watch<RequestBloc>().state;
    final artisanState = context.watch<ArtisanListBloc>().state;
    final unreadMessages =
        context.select<ConversationsCubit, int>((c) => c.state.totalUnread);

    final requests = requestState is RequestLoaded
        ? requestState.requests
        : const <dynamic>[];
    final activeRequestsCount = requestState is RequestLoaded
        ? requestState.requests.where((r) => r.isPending || r.isActive).length
        : 0;
    final pendingQuotesCount = requestState is RequestLoaded
        ? requestState.requests
            .where((r) => r.isPending)
            .fold<int>(0, (sum, r) => sum + r.quotesCount)
        : 0;
    final artisansCount =
        artisanState is ArtisanListLoaded ? artisanState.artisans.length : 0;

    return RefreshIndicator(
      color: Palette.primary,
      onRefresh: _load,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: 4 KPI Cards (DealDeck-inspired, 1st card in FasoSkills primary blue)
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  _DesktopKpiCard(
                    featured: true,
                    icon: Icons.assignment_rounded,
                    title: 'Demandes actives',
                    value: '$activeRequestsCount',
                    subtitle: '${requests.length} au total',
                    pillLabel: '+ Nouvelle',
                    onTap: () => context.push('/request-quote'),
                  ),
                  _DesktopKpiCard(
                    icon: Icons.request_quote_rounded,
                    title: 'Devis reçus',
                    value: '$pendingQuotesCount',
                    subtitle: 'En attente de choix',
                    pillLabel: 'Comparer',
                    pillColor: Palette.primary,
                    pillBg: Palette.primarySoft,
                    onTap: () => context.go('/requests'),
                  ),
                  _DesktopKpiCard(
                    icon: Icons.handyman_rounded,
                    title: 'Artisans disponibles',
                    value: '$artisansCount',
                    subtitle: 'Profils qualifiés',
                    pillLabel: 'Explorer',
                    pillColor: Palette.success,
                    pillBg: Palette.successSoft,
                    onTap: () => context.push('/artisans'),
                  ),
                  _DesktopKpiCard(
                    icon: Icons.forum_rounded,
                    title: 'Messages non lus',
                    value: '$unreadMessages',
                    subtitle: 'Messagerie directe',
                    pillLabel: 'Ouvrir',
                    pillColor: unreadMessages > 0
                        ? Palette.warning
                        : Palette.muted,
                    pillBg: unreadMessages > 0
                        ? Palette.warningSoft
                        : const Color(0xFFF1F5F9),
                    onTap: () => context.go('/discussions'),
                  ),
                ];

                if (constraints.maxWidth < 900) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: cards[0]),
                          const SizedBox(width: 16),
                          Expanded(child: cards[1]),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: cards[2]),
                          const SizedBox(width: 16),
                          Expanded(child: cards[3]),
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      Expanded(child: cards[i]),
                      if (i < cards.length - 1) const SizedBox(width: 16),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            // Row 2: Main 2-column dashboard grid
            LayoutBuilder(
              builder: (context, constraints) {
                final leftColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_categories.isNotEmpty) ...[
                      _desktopCategoriesCard(context),
                      const SizedBox(height: 24),
                    ],
                    _desktopTopArtisansCard(context, artisanState),
                  ],
                );
                final rightColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _desktopActiveRequestsCard(context, requestState),
                    const SizedBox(height: 24),
                    _desktopHighlightsCard(context),
                  ],
                );

                if (constraints.maxWidth < 980) {
                  return Column(
                    children: [
                      rightColumn,
                      const SizedBox(height: 24),
                      leftColumn,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: leftColumn),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: rightColumn),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _desktopCategoriesCard(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Corps de métier',
            actionLabel: 'Explorer tout',
            onAction: () => context.push('/artisans'),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sélectionnez un métier pour trouver des artisans qualifiés',
            style: TextStyle(fontSize: 12.5, color: Palette.muted),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 620 ? 5 : 4;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, i) {
                  final c = _categories[i];
                  return Material(
                    color: Palette.background,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.push('/artisans?category=${c.id}'),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Palette.border),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Palette.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(categoryIcon(c.icon),
                                  color: Palette.primary, size: 22),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Palette.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _desktopTopArtisansCard(
      BuildContext context, ArtisanListState state) {
    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Artisans les mieux notés',
            actionLabel: 'Voir tout',
            onAction: () => context.push('/artisans'),
          ),
          const SizedBox(height: 4),
          const Text(
            'Des professionnels vérifiés et recommandés par les clients',
            style: TextStyle(fontSize: 12.5, color: Palette.muted),
          ),
          const SizedBox(height: 16),
          if (state is ArtisanListLoading || state is ArtisanListInitial)
            const LoadingView()
          else if (state is ArtisanListError)
            ErrorState(
              message: state.message,
              onRetry: () =>
                  context.read<ArtisanListBloc>().add(const LoadArtisans()),
            )
          else if (state is! ArtisanListLoaded || state.artisans.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('Aucun artisan inscrit pour le moment.',
                  style: TextStyle(color: Palette.muted)),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final top = state.artisans.take(6).toList();
                final cols = constraints.maxWidth >= 560 ? 2 : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: top.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 108,
                  ),
                  itemBuilder: (_, i) => ArtisanCard(artisan: top[i]),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _desktopActiveRequestsCard(
      BuildContext context, RequestState state) {
    final relevant = state is RequestLoaded
        ? state.requests
            .where((r) => (r.isPending && r.quotesCount > 0) || r.isActive)
            .take(3)
            .toList()
        : const <dynamic>[];

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'À suivre',
            actionLabel: 'Mes demandes',
            onAction: () => context.go('/requests'),
          ),
          const SizedBox(height: 4),
          const Text(
            'Demandes avec devis reçus ou missions en cours',
            style: TextStyle(fontSize: 12.5, color: Palette.muted),
          ),
          const SizedBox(height: 14),
          if (state is RequestLoading || state is RequestInitial)
            const LoadingView()
          else if (relevant.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Palette.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Palette.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.assignment_turned_in_outlined,
                      size: 30, color: Palette.primary),
                  const SizedBox(height: 8),
                  const Text(
                    'Aucune action urgente',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: Palette.ink),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Publiez une demande pour recevoir des devis d’artisans.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: Palette.muted),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.push('/request-quote'),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Publier une demande'),
                    style: FilledButton.styleFrom(
                        backgroundColor: Palette.primary),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < relevant.length; i++) ...[
                  RequestCard(request: relevant[i]),
                  if (i < relevant.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _desktopHighlightsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: Palette.heroGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'FASOSKILLS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Comment ça marche ?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < _heroCards.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_heroCards[i].icon,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _heroCards[i].title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _heroCards[i].desc,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < _heroCards.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _DesktopKpiCard extends StatelessWidget {
  final bool featured;
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final String pillLabel;
  final Color? pillColor;
  final Color? pillBg;
  final VoidCallback onTap;

  const _DesktopKpiCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.pillLabel,
    required this.onTap,
    this.featured = false,
    this.pillColor,
    this.pillBg,
  });

  @override
  Widget build(BuildContext context) {
    final bg = featured ? null : Colors.white;
    final fg = featured ? Colors.white : Palette.ink;
    final muted = featured ? Colors.white.withValues(alpha: 0.8) : Palette.muted;

    return Material(
      color: bg ?? Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: featured
                ? const LinearGradient(
                    colors: [Palette.primaryDark, Palette.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: featured ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: featured ? null : Border.all(color: Palette.border),
            boxShadow: featured
                ? [
                    BoxShadow(
                      color: Palette.primary.withValues(alpha: 0.24),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Palette.ink.withValues(alpha: 0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: featured
                          ? Colors.white.withValues(alpha: 0.18)
                          : Palette.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon,
                        size: 20,
                        color: featured ? Colors.white : Palette.primary),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: featured
                          ? Colors.white.withValues(alpha: 0.2)
                          : (pillBg ?? Palette.primarySoft),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pillLabel,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: featured
                            ? Colors.white
                            : (pillColor ?? Palette.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: fg,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
