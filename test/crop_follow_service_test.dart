import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:farmtech/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('price alerts use market-specific baselines and ignore duplicate rows', () async {
    final followedError = await CropFollowService.follow(
      'Groundnut',
      8100,
      'Kurnool Mandi',
      'Kurnool',
    );
    expect(followedError, isNull);

    final notifications = <(String, String)>[];
    Future<void> collectNotification(String title, String body) async {
      notifications.add((title, body));
    }

    await CropFollowService.checkAndNotify(
      [
        {
          'commodity': 'Groundnut',
          'market': 'Kurnool Mandi',
          'district': 'Kurnool',
          'modal_price': 8100,
        },
        {
          'commodity': 'Groundnut',
          'market': 'Kurnool Mandi',
          'district': 'Kurnool',
          'modal_price': 8100,
        },
        {
          'commodity': 'Groundnut',
          'market': 'Nandyal Mandi',
          'district': 'Nandyal',
          'modal_price': 7600,
        },
      ],
      notify: collectNotification,
    );
    expect(notifications, isEmpty);

    await CropFollowService.checkAndNotify(
      [
        {
          'commodity': 'Groundnut',
          'market': 'Kurnool Mandi',
          'district': 'Kurnool',
          'modal_price': 8200,
        },
        {
          'commodity': 'Groundnut',
          'market': 'Kurnool Mandi',
          'district': 'Kurnool',
          'modal_price': 8250,
        },
        {
          'commodity': 'Groundnut',
          'market': 'Nandyal Mandi',
          'district': 'Nandyal',
          'modal_price': 7600,
        },
      ],
      notify: collectNotification,
    );

    expect(notifications, hasLength(1));
    expect(notifications.single.$1, contains('Increased (+₹150)'));
    expect(notifications.single.$2, contains('Kurnool Mandi'));

    await CropFollowService.checkAndNotify(
      [
        {
          'commodity': 'Groundnut',
          'market': 'Kurnool Mandi',
          'district': 'Kurnool',
          'modal_price': 8250,
        },
      ],
      notify: collectNotification,
    );
    expect(notifications, hasLength(1));
  });
}
