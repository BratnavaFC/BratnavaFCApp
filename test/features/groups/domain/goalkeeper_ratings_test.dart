import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/groups/domain/entities/goalkeeper_ratings.dart';

void main() {
  test('edição preserva notas e distingue zero de ausência', () {
    final ratings = GoalkeeperRatings.fromJson({
      'footworkRating': 0,
      'reflexRating': 7,
      'positioningRating': null,
    });
    expect(ratings.toUpdateJson(), {
      'updateGoalkeeperRatings': true,
      'footworkRating': 0,
      'reflexRating': 7,
      'positioningRating': null,
    });
    final roundTrip = GoalkeeperRatings.fromJson(ratings.toUpdateJson());
    expect(roundTrip.footwork, 0);
    expect(roundTrip.reflex, 7);
    expect(roundTrip.positioning, isNull);
  });

  test('dados legados sem notas não recebem zero', () {
    final ratings = GoalkeeperRatings.fromJson({});
    expect(ratings.footwork, isNull);
    expect(ratings.reflex, isNull);
    expect(ratings.positioning, isNull);
  });
}
