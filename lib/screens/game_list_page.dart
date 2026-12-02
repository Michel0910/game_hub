import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/game_controller.dart';
import '../components/game_card.dart';
import '../models/game_model.dart';
import 'game_detail_page.dart';
import 'favorite_page.dart';

class GameListPage extends StatefulWidget {
  const GameListPage({super.key});

  @override
  State<GameListPage> createState() => _GameListPageState();
}

class _GameListPageState extends State<GameListPage> {
  final GameController controller = Get.find<GameController>();
  int _featuredIndex = 0;

  Future<void> _openFreeToGameSite() async {
    final uri = Uri.parse('https://www.freetogame.com');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar('Erro', 'Não foi possível abrir o site FreeToGame.com');
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Obx(() {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filtros e Ordenação',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _featuredIndex = 0);
                          controller.clearFilters();
                          Get.back();
                        },
                        icon: const Icon(Icons.clear_all),
                        label: const Text('Limpar filtros'),
                      ),
                    ],
                  ),
                  const Divider(),
                  const Text('Plataforma', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _filterChip('Todas', 'all', controller.selectedPlatform.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setPlatformFilter(val);
                      }),
                      _filterChip('Windows', 'windows', controller.selectedPlatform.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setPlatformFilter(val);
                      }),
                      _filterChip('Navegador', 'browser', controller.selectedPlatform.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setPlatformFilter(val);
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Categoria', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _filterChip('Todas', 'all', controller.selectedCategory.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setCategoryFilter(val);
                      }),
                      _filterChip('Shooter', 'shooter', controller.selectedCategory.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setCategoryFilter(val);
                      }),
                      _filterChip('MMORPG', 'mmorpg', controller.selectedCategory.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setCategoryFilter(val);
                      }),
                      _filterChip('Strategy', 'strategy', controller.selectedCategory.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setCategoryFilter(val);
                      }),
                      _filterChip('Racing', 'racing', controller.selectedCategory.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setCategoryFilter(val);
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Ordenação', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _filterChip('Popularidade', 'popularity', controller.selectedSortBy.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setSortBy(val);
                      }),
                      _filterChip('Alfabética', 'alphabetical', controller.selectedSortBy.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setSortBy(val);
                      }),
                      _filterChip('Lançamento', 'release-date', controller.selectedSortBy.value, (val) {
                        setState(() => _featuredIndex = 0);
                        controller.setSortBy(val);
                      }),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Get.back(),
                      child: const Text('Concluir'),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _filterChip(String label, String value, String currentValue, Function(String) onSelect) {
    return ChoiceChip(
      label: Text(label),
      selected: currentValue == value,
      onSelected: (_) => onSelect(value),
    );
  }

  Widget _buildQuickSubmenus() {
    return Obx(() {
      final sort = controller.selectedSortBy.value;
      final plat = controller.selectedPlatform.value;
      final cat = controller.selectedCategory.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _submenuButton(
              icon: Icons.local_fire_department,
              label: 'Mais Procurados',
              isActive: sort == 'popularity' && plat == 'all' && cat == 'all',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.clearFilters();
              },
            ),
            const SizedBox(width: 8),
            _submenuButton(
              icon: Icons.new_releases,
              label: 'Lançamentos',
              isActive: sort == 'release-date',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.setSortBy('release-date');
              },
            ),
            const SizedBox(width: 8),
            _submenuButton(
              icon: Icons.sort_by_alpha,
              label: 'Melhores A–Z',
              isActive: sort == 'alphabetical',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.setSortBy('alphabetical');
              },
            ),
            const SizedBox(width: 8),
            _submenuButton(
              icon: Icons.desktop_windows,
              label: 'Jogos PC',
              isActive: plat == 'windows',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.setPlatformFilter(plat == 'windows' ? 'all' : 'windows');
              },
            ),
            const SizedBox(width: 8),
            _submenuButton(
              icon: Icons.public,
              label: 'Navegador',
              isActive: plat == 'browser',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.setPlatformFilter(plat == 'browser' ? 'all' : 'browser');
              },
            ),
            const SizedBox(width: 8),
            _submenuButton(
              icon: Icons.gps_fixed,
              label: 'Shooter',
              isActive: cat == 'shooter',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.setCategoryFilter(cat == 'shooter' ? 'all' : 'shooter');
              },
            ),
            const SizedBox(width: 8),
            _submenuButton(
              icon: Icons.shield,
              label: 'MMORPG',
              isActive: cat == 'mmorpg',
              onTap: () {
                setState(() => _featuredIndex = 0);
                controller.setCategoryFilter(cat == 'mmorpg' ? 'all' : 'mmorpg');
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _submenuButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      avatar: Icon(
        icon,
        size: 16,
        color: isActive ? Colors.white : Colors.white70,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          color: isActive ? Colors.white : Colors.white70,
        ),
      ),
      selected: isActive,
      selectedColor: const Color(0xFF4799EB),
      backgroundColor: const Color(0xFF25252B).withValues(alpha: 0.85),
      side: BorderSide.none,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildFeaturedSection(List<GameModel> games, bool isDesktop) {
    final featuredList = games.take(6).toList();
    if (featuredList.isEmpty) return const SizedBox.shrink();

    final safeIndex = _featuredIndex >= featuredList.length ? 0 : _featuredIndex;
    final currentFeatured = featuredList[safeIndex];

    final heroBanner = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(
              currentFeatured.thumbnail,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              width: double.infinity,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.88),
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            bottom: 24,
            right: isDesktop ? 160 : 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DESTAQUE',
                  style: TextStyle(
                    color: Color(0xFF4799EB),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  currentFeatured.title.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: isDesktop ? 26 : 20,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  currentFeatured.shortDescription,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    controller.loadGameDetail(currentFeatured.id);
                    Get.to(() => GameDetailPage(gameId: currentFeatured.id));
                  },
                  child: const Text(
                    'Jogar Grátis',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (!isDesktop) {
      return heroBanner;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: heroBanner),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF18181C).withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: List.generate(featuredList.length, (index) {
                final item = featuredList[index];
                final isSelected = index == safeIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _featuredIndex = index),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              item.thumbnail,
                              width: 56,
                              height: 36,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.white : Colors.white70,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  String _sectionTitle() {
    if (controller.searchQuery.value.isNotEmpty) {
      return 'Resultados da Busca (${controller.filteredGames.length})';
    }
    switch (controller.selectedSortBy.value) {
      case 'release-date':
        return 'Lançamentos Recentes';
      case 'alphabetical':
        return 'Catálogo em Ordem Alfabética';
      default:
        return 'Jogos em Alta & Mais Procurados';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121215),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF18181C).withValues(alpha: 0.78),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.sports_esports, color: Color(0xFF4799EB)),
            SizedBox(width: 8),
            Text('Game Hub', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar lista',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _featuredIndex = 0);
              controller.fetchGames();
            },
          ),
          IconButton(
            tooltip: 'Filtros e Ordenação',
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
          Obx(() => Badge(
                label: Text('${controller.favoriteGames.length}'),
                isLabelVisible: controller.favoriteGames.isNotEmpty,
                child: IconButton(
                  tooltip: 'Favoritos',
                  icon: const Icon(Icons.favorite),
                  onPressed: () => Get.to(() => FavoritePage()),
                ),
              )),
          const SizedBox(width: 12),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Imagem de plano de fundo ocupando 100% da página
          Positioned.fill(
            child: Image.asset(
              'assets/gow_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              width: double.infinity,
              height: double.infinity,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: const Color(0xFF121215)),
            ),
          ),
          // 2. Camada escura translúcida para deixar o fundo bem visível e legível
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF121215).withValues(alpha: 0.42),
                    const Color(0xFF121215).withValues(alpha: 0.58),
                    const Color(0xFF121215).withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
          ),
          // 3. Conteúdo principal da tela
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                            child: Obx(() => TextField(
                                  controller: controller.searchTextController,
                                  onChanged: controller.updateSearchQuery,
                                  decoration: InputDecoration(
                                    hintText: 'Buscar jogo pelo nome...',
                                    filled: true,
                                    fillColor: const Color(0xFF202024).withValues(alpha: 0.85),
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: controller.searchQuery.value.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear),
                                            onPressed: controller.clearSearch,
                                          )
                                        : null,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                )),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildQuickSubmenus(),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: Obx(() {
                              if (controller.isLoading.value) {
                                return const Center(child: CircularProgressIndicator());
                              }

                              if (controller.errorMessage.value.isNotEmpty) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.wifi_off, size: 56, color: Colors.redAccent),
                                        const SizedBox(height: 12),
                                        Text(
                                          controller.errorMessage.value,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                        const SizedBox(height: 16),
                                        ElevatedButton.icon(
                                          onPressed: controller.fetchGames,
                                          icon: const Icon(Icons.refresh),
                                          label: const Text('Tentar novamente'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (controller.filteredGames.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.search_off, size: 56, color: Colors.grey),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Nenhum jogo encontrado.',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: controller.clearFilters,
                                        child: const Text('Limpar busca e filtros'),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  final isDesktop = constraints.maxWidth >= 850;
                                  final crossAxisCount = constraints.maxWidth >= 900
                                      ? 3
                                      : (constraints.maxWidth >= 560 ? 2 : 1);

                                  final showFeatured = controller.searchQuery.value.isEmpty;

                                  return CustomScrollView(
                                    slivers: [
                                      if (showFeatured)
                                        SliverToBoxAdapter(
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                                            child: _buildFeaturedSection(
                                              controller.filteredGames,
                                              isDesktop,
                                            ),
                                          ),
                                        ),
                                      SliverToBoxAdapter(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                          child: Text(
                                            _sectionTitle(),
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SliverPadding(
                                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                        sliver: SliverGrid(
                                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: crossAxisCount,
                                            crossAxisSpacing: 16,
                                            mainAxisSpacing: 16,
                                            childAspectRatio: 1.22,
                                          ),
                                          delegate: SliverChildBuilderDelegate(
                                            (context, index) {
                                              final game = controller.filteredGames[index];
                                              return GameCard(
                                                game: game,
                                                onTap: () {
                                                  controller.loadGameDetail(game.id);
                                                  Get.to(() => GameDetailPage(gameId: game.id));
                                                },
                                              );
                                            },
                                            childCount: controller.filteredGames.length,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  color: const Color(0xFF18181C).withValues(alpha: 0.85),
                  child: InkWell(
                    onTap: _openFreeToGameSite,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Dados fornecidos por ', style: TextStyle(fontSize: 12)),
                        Text(
                          'FreeToGame.com',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            color: Colors.blueAccent,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.open_in_new, size: 12, color: Colors.blueAccent),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}