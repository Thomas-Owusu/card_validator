import '../models/saved_card.dart';
import '../core/services/local_storage.dart';

class CardRepository {
  final LocalStorageService _storageService = LocalStorageService();

  Future<List<SavedCard>> getSavedCards() async {
    return await _storageService.loadCards();
  }

  Future<void> saveCard(SavedCard card) async {
    final cards = await _storageService.loadCards();
    cards.add(card);
    await _storageService.saveCards(cards);
  }

  Future<void> updateCard(SavedCard updatedCard) async {
    final cards = await _storageService.loadCards();
    final index = cards.indexWhere((card) => card.number == updatedCard.number);
    
    if (index != -1) {
      cards[index] = updatedCard;
      await _storageService.saveCards(cards);
    }
  }

  Future<void> deleteCard(String cardNumber) async {
    final cards = await _storageService.loadCards();
    cards.removeWhere((card) => card.number == cardNumber);
    await _storageService.saveCards(cards);
  }

  Future<void> clearAllCards() async {
    await _storageService.saveCards([]);
  }

  Future<List<String>> getBannedCountries() async {
    return await _storageService.getBannedCountries();
  }

  Future<void> updateBannedCountries(List<String> countries) async {
    await _storageService.saveBannedCountries(countries);
  }

  Future<bool> getSessionOnlyMode() async {
    return await _storageService.getSessionOnlyMode();
  }

  Future<void> toggleSessionOnlyMode(bool enabled) async {
    await _storageService.saveSessionOnlyMode(enabled);
  }

  Future<bool> cardExists(String cardNumber) async {
    final cards = await _storageService.loadCards();
    return cards.any((card) => card.number == cardNumber);
  }

  Future<SavedCard?> getCardByNumber(String cardNumber) async {
    final cards = await _storageService.loadCards();
    try {
      return cards.firstWhere((card) => card.number == cardNumber);
    } catch (e) {
      return null;
    }
  }
}
