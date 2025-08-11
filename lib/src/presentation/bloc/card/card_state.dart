part of 'card_cubit.dart';

enum CardStatus { idle, submitting, success, failure }

class CardState extends Equatable {
  const CardState({
    this.status = CardStatus.idle,
    this.saved = const <SavedCard>[],
    this.errorMessage,
    this.bannedCountries = const <String>['KP', 'IR'],
    this.sessionOnlyMode = false,
  });

  final CardStatus status;
  final List<SavedCard> saved;
  final String? errorMessage;
  final List<String> bannedCountries;
  final bool sessionOnlyMode;

  CardState copyWith({
    CardStatus? status,
    List<SavedCard>? saved,
    String? errorMessage,
    List<String>? bannedCountries,
    bool? sessionOnlyMode,
  }) {
    return CardState(
      status: status ?? this.status,
      saved: saved ?? this.saved,
      errorMessage: errorMessage,
      bannedCountries: bannedCountries ?? this.bannedCountries,
      sessionOnlyMode: sessionOnlyMode ?? this.sessionOnlyMode,
    );
  }

  @override
  List<Object?> get props => [status, saved, errorMessage, bannedCountries, sessionOnlyMode];
}


