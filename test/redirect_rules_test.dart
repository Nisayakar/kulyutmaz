import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/router/redirect_rules.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/role_state.dart';

String? redirect(
  String location, {
  bool isLoggedIn = true,
  bool isRoleLoading = false,
  RoleState? roleState = const RoleState(role: AppRole.user, isActive: true),
  bool isResettingPassword = false,
}) => resolveRedirect(
  location: location,
  isLoggedIn: isLoggedIn,
  isRoleLoading: isRoleLoading,
  roleState: roleState,
  isResettingPassword: isResettingPassword,
);

void main() {
  test('0: şifre sıfırlanırken /forgot-password izinlidir', () {
    expect(redirect('/forgot-password', isResettingPassword: true), isNull);
  });

  test('1: oturum yokken giriş öncesi ekranlar izinlidir', () {
    for (final path in [
      '/login',
      '/register',
      '/forgot-password',
      '/verify-email',
    ]) {
      expect(redirect(path, isLoggedIn: false, roleState: null), isNull);
    }
  });

  test('2: oturum yokken diğer yollar /login a yönlenir', () {
    expect(redirect('/', isLoggedIn: false, roleState: null), '/login');
    expect(redirect('/home', isLoggedIn: false, roleState: null), '/login');
  });

  test('3: rol yüklenirken / a yönlenir', () {
    expect(redirect('/', isRoleLoading: true, roleState: null), isNull);
    expect(redirect('/home', isRoleLoading: true, roleState: null), '/');
  });

  test('4: askıya alınmış hesap /suspended a yönlenir', () {
    const suspended = RoleState(role: AppRole.user, isActive: false);
    expect(redirect('/suspended', roleState: suspended), isNull);
    expect(redirect('/home', roleState: suspended), '/suspended');
    const noRole = RoleState(role: null, isActive: false);
    expect(redirect('/', roleState: noRole), '/suspended');
  });

  test('5: aktif hesap giriş öncesi ekranlardan ana sayfaya yönlenir', () {
    for (final path in [
      '/',
      '/login',
      '/register',
      '/forgot-password',
      '/verify-email',
      '/suspended',
    ]) {
      expect(redirect(path), '/home');
    }
    const admin = RoleState(role: AppRole.admin, isActive: true);
    expect(redirect('/login', roleState: admin), '/admin');
  });

  test('6: rolün kendi yoluna ve alt yollarına izin verilir', () {
    expect(redirect('/home'), isNull);
    const admin = RoleState(role: AppRole.admin, isActive: true);
    expect(redirect('/admin', roleState: admin), isNull);
    expect(redirect('/admin/rules', roleState: admin), isNull);
  });

  test('7: diğer yollar rolün ana sayfasına yönlenir', () {
    expect(redirect('/admin'), '/home');
    expect(redirect('/unknown'), '/home');
    const analyst = RoleState(role: AppRole.analyst, isActive: true);
    expect(redirect('/administrator', roleState: analyst), '/analyst');
    const family = RoleState(role: AppRole.familyViewer, isActive: true);
    expect(redirect('/home', roleState: family), '/family');
  });

  test('ortak yol: her rol /how-it-works yoluna erişir', () {
    for (final role in AppRole.values) {
      final state = RoleState(role: role, isActive: true);
      expect(redirect('/how-it-works', roleState: state), isNull);
    }
  });

  test('ortak yol: askıya alınmış ve oturumsuz kullanıcı erişemez', () {
    const suspended = RoleState(role: AppRole.user, isActive: false);
    expect(redirect('/how-it-works', roleState: suspended), '/suspended');
    expect(
      redirect('/how-it-works', isLoggedIn: false, roleState: null),
      '/login',
    );
  });
}
