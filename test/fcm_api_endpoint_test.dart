import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/core/const/string_const/api_endpoint.dart';

void main() {
  test('save FCM token uses authenticated user route', () {
    expect(APIEndpoin.saveFcmToken, 'user/save-token');
    expect(APIEndpoin.saveFcmToken, isNot(contains('users/')));
  });
}
