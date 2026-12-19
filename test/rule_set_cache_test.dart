import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/rule_set_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_rule_set.dart';

void main() {
  test('kaydedilen kural seti aynı değerlerle geri okunur', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = RuleSetCache();
    final ruleSet = buildTestRuleSet();

    await cache.save(ruleSet);
    final loaded = await cache.load();

    expect(loaded, isNotNull);
    expect(loaded!.toJson(), ruleSet.toJson());
  });

  test('kayıt yokken null döner', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await RuleSetCache().load(), isNull);
  });

  test('bozuk JSON silinir ve null döner', () async {
    SharedPreferences.setMockInitialValues({'rule_set_cache': '{bozuk'});

    expect(await RuleSetCache().load(), isNull);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('rule_set_cache'), isFalse);
  });
}
