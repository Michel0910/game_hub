import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/game_controller.dart';
import '../components/game_card.dart';
import 'game_detail_page.dart';

class FavoritePage extends StatelessWidget {
  final GameController controller = Get.find<GameController>();

  FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121215),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF18181C).withValues(alpha: 0.78),
        elevation: 0,
        title: const Text('Meus Favoritos', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/gow_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: const Color(0xFF121215)),
            ),
          ),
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
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Obx(() {
                  if (controller.favoriteGames.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite_border, size: 64, color: Colors.white54),
                          SizedBox(height: 12),
                          Text(
                            'Nenhum jogo favoritado ainda.',
                            style: TextStyle(fontSize: 16, color: Colors.white70),
                          ),
                        ],
                      ),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 900
                          ? 3
                          : (constraints.maxWidth >= 560 ? 2 : 1);

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.22,
                        ),
                        itemCount: controller.favoriteGames.length,
                        itemBuilder: (context, index) {
                          final game = controller.favoriteGames[index];
                          return GameCard(
                            game: game,
                            onTap: () {
                              controller.loadGameDetail(game.id);
                              Get.to(() => GameDetailPage(gameId: game.id));
                            },
                          );
                        },
                      );
                    },
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}