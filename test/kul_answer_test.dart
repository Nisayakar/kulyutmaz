import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/kul_answer.dart';
import 'package:kulyutmaz/services/kul_actions.dart';

Map<String, dynamic> _json() => {
  'id': 3,
  'title': 'Ailemi nasıl eklerim?',
  'category': 'uygulama',
  'mood': 'happy',
  'action': 'join_family',
  'roles': ['user', 'family_viewer'],
  'sort_order': 25,
  'examples': ['ailemi nasıl eklerim'],
  'keywords': ['aile'],
  'answer': 'Ailem ekranını aç.',
  'is_active': true,
};

void main() {
  test('fromJson ve toJson gidiş dönüş', () {
    expect(KulAnswer.fromJson(_json()).toJson(), _json());
  });

  test('bilinmeyen eylem null, bilinmeyen rol atılır', () {
    final answer = KulAnswer.fromJson({
      ..._json(),
      'action': 'fly',
      'roles': ['admin_x', 'user'],
    });
    expect(answer.action, isNull);
    expect(answer.roles, [AppRole.user]);
  });

  test('bilinmeyen kategori veya ifadeli satır atlanır', () {
    final answers = KulAnswer.listFromJson([
      {..._json(), 'category': 'diger'},
      {..._json(), 'mood': 'angry'},
      _json(),
    ]);
    expect(answers, hasLength(1));
  });

  test('kulActionPath tablodaki yolları verir', () {
    const paths = {
      KulAction.analyze: ('/home/analyze', null),
      KulAction.history: ('/home/history', null),
      KulAction.reports: ('/home/reports', null),
      KulAction.feed: ('/home/feed', '/family/feed'),
      KulAction.family: ('/home/family', null),
      KulAction.joinFamily: ('/home/join-family', '/family/join'),
      KulAction.familyAlerts: (null, '/family/alerts'),
      KulAction.settings: ('/home/settings', '/family/settings'),
      KulAction.profile: ('/home/profile', '/family/profile'),
      KulAction.howItWorks: ('/how-it-works', '/how-it-works'),
    };
    expect(paths.keys, KulAction.values);
    for (final MapEntry(key: action, value: (user, family)) in paths.entries) {
      expect(kulActionPath(action, AppRole.user), user);
      expect(kulActionPath(action, AppRole.familyViewer), family);
      expect(kulActionPath(action, AppRole.admin), isNull);
      expect(kulActionPath(action, AppRole.analyst), isNull);
    }
  });
}
