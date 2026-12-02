import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/game_model.dart';
import '../models/game_detail_model.dart';
import '../services/game_service.dart';

class GameController extends GetxController {
  final GameService _service = Get.put(GameService());

  // Estados da listagem
  final RxList<GameModel> _allFetchedGames = <GameModel>[].obs;
  final RxList<GameModel> filteredGames = <GameModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Busca local
  final RxString searchQuery = ''.obs;
  final TextEditingController searchTextController = TextEditingController();

  // Filtros e ordenação
  final RxString selectedPlatform = 'all'.obs;
  final RxString selectedCategory = 'all'.obs;
  final RxString selectedSortBy = 'popularity'.obs;

  // Detalhes do jogo selecionado
  final Rxn<GameDetailModel> selectedGameDetail = Rxn<GameDetailModel>();
  final RxBool isLoadingDetail = false.obs;
  final RxString detailErrorMessage = ''.obs;

  // Favoritos em memória
  final RxList<GameModel> favoriteGames = <GameModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchGames();
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }

  Future<void> fetchGames() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final games = await _service.fetchGames(
        platform: selectedPlatform.value,
        category: selectedCategory.value,
        sortBy: selectedSortBy.value,
      );

      _allFetchedGames.assignAll(games);
      _applyLocalSearch();
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      _allFetchedGames.clear();
      filteredGames.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    _applyLocalSearch();
  }

  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
    _applyLocalSearch();
  }

  void _applyLocalSearch() {
    if (searchQuery.value.trim().isEmpty) {
      filteredGames.assignAll(_allFetchedGames);
    } else {
      final queryLower = searchQuery.value.toLowerCase().trim();
      filteredGames.assignAll(
        _allFetchedGames.where((game) => game.title.toLowerCase().contains(queryLower)).toList(),
      );
    }
  }

  Future<void> setPlatformFilter(String platform) async {
    selectedPlatform.value = platform;
    await fetchGames();
  }

  Future<void> setCategoryFilter(String category) async {
    selectedCategory.value = category;
    await fetchGames();
  }

  Future<void> setSortBy(String sortBy) async {
    selectedSortBy.value = sortBy;
    await fetchGames();
  }

  Future<void> clearFilters() async {
    selectedPlatform.value = 'all';
    selectedCategory.value = 'all';
    selectedSortBy.value = 'popularity';
    clearSearch();
    await fetchGames();
  }

  Future<void> loadGameDetail(int id) async {
    try {
      isLoadingDetail.value = true;
      detailErrorMessage.value = '';
      selectedGameDetail.value = null;

      final detail = await _service.fetchGameDetail(id);
      selectedGameDetail.value = detail;
    } catch (e) {
      detailErrorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoadingDetail.value = false;
    }
  }

  bool isFavorite(int id) {
    return favoriteGames.any((game) => game.id == id);
  }

  void toggleFavoriteFromDetail(GameDetailModel detail) {
    if (isFavorite(detail.id)) {
      removeFavorite(detail.id);
    } else {
      final gameToAdd = GameModel(
        id: detail.id,
        title: detail.title,
        thumbnail: detail.thumbnail,
        shortDescription: detail.description,
        genre: detail.genre,
        platform: detail.platform,
        releaseDate: detail.releaseDate,
      );
      favoriteGames.add(gameToAdd);
      Get.snackbar(
        'Favoritos',
        '${detail.title} adicionado aos favoritos!',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  void removeFavorite(int id) {
    final removedGame = favoriteGames.firstWhereOrNull((g) => g.id == id);
    favoriteGames.removeWhere((game) => game.id == id);
    if (removedGame != null) {
      Get.snackbar(
        'Removido',
        '${removedGame.title} removido dos favoritos.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }
}