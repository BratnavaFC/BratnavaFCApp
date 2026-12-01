/// Avaliações independentes da função de goleiro; null significa não avaliado.
class GoalkeeperRatings {
  const GoalkeeperRatings({this.footwork, this.reflex, this.positioning});

  final int? footwork;
  final int? reflex;
  final int? positioning;

  factory GoalkeeperRatings.fromJson(Map<String, dynamic> json) =>
      GoalkeeperRatings(
        footwork: (json['footworkRating'] as num?)?.toInt(),
        reflex: (json['reflexRating'] as num?)?.toInt(),
        positioning: (json['positioningRating'] as num?)?.toInt(),
      );

  Map<String, dynamic> toUpdateJson() => {
        'updateGoalkeeperRatings': true,
        'footworkRating': footwork,
        'reflexRating': reflex,
        'positioningRating': positioning,
      };
}
