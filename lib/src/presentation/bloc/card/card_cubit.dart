import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../models/saved_card.dart';
import '../../../../models/card_requirements.dart';
import '../../../../repositories/card_repository.dart';

part 'card_state.dart';

class CardCubit extends Cubit<CardState> {
  CardCubit({CardRepository? repository}) 
      : _repository = repository ?? CardRepository(),
        super(const CardState());

  final CardRepository _repository;

  Future<void> loadSessionCards() async {
    try {
      final cards = await _repository.getSavedCards();
      final bannedCountries = await _repository.getBannedCountries();
      final sessionOnly = await _repository.getSessionOnlyMode();
      
      emit(state.copyWith(
        saved: cards,
        bannedCountries: bannedCountries,
        sessionOnlyMode: sessionOnly,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CardStatus.failure,
        errorMessage: 'Failed to load cards: $e',
      ));
    }
  }

  Future<void> saveCard(SavedCard card) async {
    try {
      emit(state.copyWith(status: CardStatus.submitting));
      
      await _repository.saveCard(card);
      final cards = await _repository.getSavedCards();
      
      emit(state.copyWith(
        status: CardStatus.success,
        saved: cards,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CardStatus.failure,
        errorMessage: 'Failed to save card: $e',
      ));
    }
  }

  Future<void> deleteCard(String cardNumber) async {
    try {
      emit(state.copyWith(status: CardStatus.submitting));
      
      await _repository.deleteCard(cardNumber);
      final cards = await _repository.getSavedCards();
      
      emit(state.copyWith(
        status: CardStatus.success,
        saved: cards,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CardStatus.failure,
        errorMessage: 'Failed to delete card: $e',
      ));
    }
  }

  Future<void> updateBannedCountries(List<String> countries) async {
    try {
      await _repository.updateBannedCountries(countries);
      emit(state.copyWith(bannedCountries: countries));
    } catch (e) {
      emit(state.copyWith(
        status: CardStatus.failure,
        errorMessage: 'Failed to update banned countries: $e',
      ));
    }
  }

  Future<void> toggleSessionOnlyMode(bool enabled) async {
    try {
      await _repository.toggleSessionOnlyMode(enabled);
      
      List<SavedCard> cards = state.saved;
      if (enabled) {
        cards = [];
      }
      
      emit(state.copyWith(
        sessionOnlyMode: enabled,
        saved: cards,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CardStatus.failure,
        errorMessage: 'Failed to toggle session mode: $e',
      ));
    }
  }

  Future<void> submit({
    required String number,
    required String cvv,
    required int expMonth,
    required int expYear,
    required String countryCode,
    required String holderName,
  }) async {
    emit(state.copyWith(status: CardStatus.submitting, errorMessage: null));
    final normalized = number.replaceAll(RegExp(r'[^0-9]'), '');

    if (state.saved.any((c) => c.number == normalized)) {
      emit(state.copyWith(
          status: CardStatus.failure, errorMessage: 'Card already captured'));
      return;
    }

    if (state.bannedCountries.contains(countryCode.toUpperCase())) {
      emit(state.copyWith(
          status: CardStatus.failure, errorMessage: 'Country is banned'));
      return;
    }

    final requirements = getRequirementsForCountry(countryCode.toUpperCase());

    if (normalized.length != requirements.maxCardNumberLength) {
      emit(state.copyWith(
          status: CardStatus.failure, 
          errorMessage: 'Card number must be ${requirements.maxCardNumberLength} digits for ${countryCode.toUpperCase()}'));
      return;
    }

    if (cvv.length != requirements.cvvLength) {
      emit(state.copyWith(
          status: CardStatus.failure, 
          errorMessage: 'CVV must be ${requirements.cvvLength} digits for ${countryCode.toUpperCase()}'));
      return;
    }

    if (!_isLuhnValid(normalized)) {
      emit(state.copyWith(
          status: CardStatus.failure, errorMessage: 'Invalid card number'));
      return;
    }

    final String type = inferCardType(normalized);
    
    if (!isCardTypeAllowedForCountry(type, countryCode.toUpperCase())) {
      emit(state.copyWith(
          status: CardStatus.failure, 
          errorMessage: '$type cards are not supported in ${countryCode.toUpperCase()}'));
      return;
    }

    final cardExpiry = DateTime(expYear, expMonth);
    final now = DateTime.now();
    if (cardExpiry.isBefore(now)) {
      emit(state.copyWith(
          status: CardStatus.failure, 
          errorMessage: 'Card expiration date has already passed'));
      return;
    }

    final SavedCard details = SavedCard(
      number: normalized,
      type: type,
      cvv: cvv,
      expMonth: expMonth,
      expYear: expYear,
      country: countryCode.toUpperCase(),
      holderName: holderName,
    );

    await saveCard(details);
  }

  void removeAt(int index) async {
    if (index >= 0 && index < state.saved.length) {
      final card = state.saved[index];
      await deleteCard(card.number);
    }
  }

  Future<void> editCard(SavedCard originalCard, SavedCard updatedCard) async {
    try {
      emit(state.copyWith(status: CardStatus.submitting));
      
      await _repository.updateCard(updatedCard);
      final cards = await _repository.getSavedCards();
      
      emit(state.copyWith(
        status: CardStatus.success,
        saved: cards,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CardStatus.failure,
        errorMessage: 'Failed to update card: $e',
      ));
    }
  }

  void clearSession() {
    emit(state.copyWith(saved: []));
  }

  void resetStatus() {
    emit(state.copyWith(
      status: CardStatus.idle,
      errorMessage: null,
    ));
  }

  void clearError() {
    emit(state.copyWith(
      status: CardStatus.idle,
      errorMessage: null,
    ));
  }

  bool _isLuhnValid(String digits) {
    final sanitized = digits.replaceAll(RegExp(r'[^0-9]'), '');
    if (sanitized.isEmpty) return false;
    int sum = 0;
    bool doubleIt = false;
    for (int i = sanitized.length - 1; i >= 0; i--) {
      int n = int.parse(sanitized[i]);
      if (doubleIt) {
        n *= 2;
        if (n > 9) {
          n -= 9;
        }
      }
      sum += n;
      doubleIt = !doubleIt;
    }
    return sum % 10 == 0;
  }

  String inferCardType(String number) {
    final n = number.replaceAll(RegExp(r'\s'), '');
    if (RegExp(r'^4[0-9]{6,}$').hasMatch(n)) {
      return 'Visa';
    }
    if (RegExp(r'^(5[1-5][0-9]{5,}|2(2[2-9][0-9]{4,}|[3-6][0-9]{4,}|7[01][0-9]{4,}|720[0-9]{3,}))$')
        .hasMatch(n)) {
      return 'MasterCard';
    }
    if (RegExp(r'^3[47][0-9]{5,}$').hasMatch(n)) {
      return 'AmEx';
    }
    if (RegExp(r'^6(?:011|5[0-9]{2})[0-9]{3,}$').hasMatch(n)) {
      return 'Discover';
    }
    if (RegExp(r'^(?:2131|1800|35\d{3})\d{11}$').hasMatch(n)) {
      return 'JCB';
    }
    if (RegExp(r'^62[0-9]{14,17}$').hasMatch(n)) {
      return 'UnionPay';
    }
    if (RegExp(r'^6[0-9]{15}$').hasMatch(n)) {
      return 'RuPay';
    }
    if (RegExp(r'^(?:636368|438935|504175|451416|636297)\d{10}$').hasMatch(n)) {
      return 'Elo';
    }
    if (RegExp(r'^2[0-9]{15}$').hasMatch(n)) {
      return 'Mir';
    }
    if (RegExp(r'^9792[0-9]{12}$').hasMatch(n)) {
      return 'Troy';
    }
    return 'Unknown';
  }

  CardRequirements getRequirementsForCountry(String countryCode) {
    return CardRequirements.getRequirementsForCountry(countryCode);
  }

  bool isCardTypeAllowedForCountry(String cardType, String countryCode) {
    final requirements = getRequirementsForCountry(countryCode);
    return requirements.allowedCardTypes.contains(cardType);
  }
}


