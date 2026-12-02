import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/game_controller.dart';
import '../models/game_detail_model.dart';

class GameDetailPage extends StatelessWidget {
  final int gameId;
  final GameController controller = Get.find<GameController>();

  GameDetailPage({super.key, required this.gameId});

  Future<void> _launchGameUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar('Erro', 'Não foi possível abrir o link do jogo');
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
        title: const Text('Detalhes do Jogo', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Obx(() {
            final detail = controller.selectedGameDetail.value;
            if (detail == null) return const SizedBox.shrink();
            final isFav = controller.isFavorite(detail.id);
            return IconButton(
              tooltip: isFav ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.redAccent : Colors.white,
              ),
              onPressed: () => controller.toggleFavoriteFromDetail(detail),
            );
          }),
          const SizedBox(width: 8),
        ],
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
                    const Color(0xFF121215).withValues(alpha: 0.45),
                    const Color(0xFF121215).withValues(alpha: 0.65),
                    const Color(0xFF121215).withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Obx(() {
              if (controller.isLoadingDetail.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.detailErrorMessage.value.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(
                          controller.detailErrorMessage.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => controller.loadGameDetail(gameId),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final GameDetailModel? detail = controller.selectedGameDetail.value;
              if (detail == null) {
                return const Center(child: Text('Detalhes não disponíveis.'));
              }

              final List<dynamic> screenshotsList = [];

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.network(
                              detail.thumbnail,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF18181C).withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      detail.title,
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4799EB),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'FREE TO PLAY',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Chip(label: Text(detail.genre)),
                                  Chip(label: Text(detail.platform)),
                                  if (detail.developer.isNotEmpty)
                                    Chip(label: Text('Dev: ${detail.developer}')),
                                  if (detail.publisher.isNotEmpty)
                                    Chip(label: Text('Pub: ${detail.publisher}')),
                                  if (detail.releaseDate.isNotEmpty)
                                    Chip(label: Text('Lançamento: ${detail.releaseDate}')),
                                ],
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Sobre o Jogo',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                detail.description,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF4799EB),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () => _launchGameUrl(detail.gameUrl),
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text(
                                    'Jogar Agora no Site Oficial',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (detail.minimumSystemRequirements != null) ...[
                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF18181C).withValues(alpha: 0.82),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Requisitos Mínimos do Sistema',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                _reqRow('Sistema Operacional', detail.minimumSystemRequirements!.os),
                                _reqRow('Processador', detail.minimumSystemRequirements!.processor),
                                _reqRow('Memória', detail.minimumSystemRequirements!.memory),
                                _reqRow('Placa de Vídeo', detail.minimumSystemRequirements!.graphics),
                                _reqRow('Armazenamento', detail.minimumSystemRequirements!.storage),
                              ],
                            ),
                          ),
                        ],
                        if (screenshotsList.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          const Text(
                            'Capturas de Tela',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 180,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: screenshotsList.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final item = screenshotsList[index];
                                final String imgUrl = item is String ? item : (item.image ?? '');
                                if (imgUrl.isEmpty) return const SizedBox.shrink();
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    imgUrl,
                                    width: 300,
                                    fit: BoxFit.cover,
                                    filterQuality: FilterQuality.high,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _reqRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 14, color: Colors.white70),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}