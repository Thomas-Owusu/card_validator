import 'package:equatable/equatable.dart';

class SavedCard extends Equatable {
  const SavedCard({
    required this.number,
    required this.type,
    required this.cvv,
    required this.expMonth,
    required this.expYear,
    required this.country,
    required this.holderName,
  });

  final String number;
  final String type;
  final String cvv;
  final int expMonth;
  final int expYear;
  final String country; 
  final String holderName;

  bool get isExpired {
    final now = DateTime.now();
    final cardExpiry = DateTime(expYear, expMonth);
    return cardExpiry.isBefore(now);
  }

  SavedCard copyWith({
    String? number,
    String? type,
    String? cvv,
    int? expMonth,
    int? expYear,
    String? country,
    String? holderName,
  }) {
    return SavedCard(
      number: number ?? this.number,
      type: type ?? this.type,
      cvv: cvv ?? this.cvv,
      expMonth: expMonth ?? this.expMonth,
      expYear: expYear ?? this.expYear,
      country: country ?? this.country,
      holderName: holderName ?? this.holderName,
    );
  }

  Map<String, dynamic> toJson() => {
        'number': number,
        'type': type,
        'cvv': cvv,
        'expMonth': expMonth,
        'expYear': expYear,
        'country': country,
        'holderName': holderName,
      };

  factory SavedCard.fromJson(Map<String, dynamic> json) => SavedCard(
        number: json['number'] as String,
        type: json['type'] as String,
        cvv: json['cvv'] as String,
        expMonth: json['expMonth'] as int,
        expYear: json['expYear'] as int,
        country: json['country'] as String,
        holderName: json['holderName'] as String? ?? 'Unknown',
      );

  @override
  List<Object?> get props => [number, type, cvv, expMonth, expYear, country, holderName];
}
