import 'package:flutter_test/flutter_test.dart';
import 'package:aspiron_app/features/auth/domain/user_session.dart';

void main() {
  group('UserSession & UserModel Tests', () {
    test('Serializes and deserializes UserSession accurately', () {
      const user = UserModel(
        id: 'usr_test_101',
        name: 'Arun Kumar',
        phone: '9847123456',
        email: 'arun@aspiron.app',
        enrolledBatchId: 'batch_kpsc_hi_2026',
        batchName: 'Kerala PSC Health Inspector Regular 2026',
        batchCode: 'HI-REG-2026',
      );

      const session = UserSession(
        token: 'sample_jwt_token_xyz',
        sessionId: 'sess_12345',
        user: user,
      );

      final encoded = session.encode();
      final decoded = UserSession.decode(encoded);

      expect(decoded, isNotNull);
      expect(decoded!.token, equals('sample_jwt_token_xyz'));
      expect(decoded.sessionId, equals('sess_12345'));
      expect(decoded.user.name, equals('Arun Kumar'));
      expect(decoded.user.phone, equals('9847123456'));
      expect(decoded.user.batchCode, equals('HI-REG-2026'));
    });
  });
}
