import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/models/game_fake_domain.dart';
import 'package:kulyutmaz/models/game_fake_domain_input.dart';
import 'package:kulyutmaz/repositories/game_repository.dart';

import 'test_game_deck.dart';

class FakeGameRepository implements GameRepository {
  bool online = true;
  final saved = <GameFakeDomainInput>[];

  @override
  Future<List<GameFakeDomain>> fetchActiveFakes() async {
    if (!online) throw const AppException(AppStrings.noInternet);
    return buildTestFakes();
  }

  @override
  Future<List<GameFakeDomain>> fetchAllFakes() => fetchActiveFakes();

  @override
  Future<GameFakeDomain?> fetchFake(int id) async => null;

  @override
  Future<void> saveFake(GameFakeDomainInput input, {int? id}) async =>
      saved.add(input);

  @override
  Future<void> deleteFake(int id) async {}
}
