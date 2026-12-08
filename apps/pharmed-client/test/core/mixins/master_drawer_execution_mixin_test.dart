import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/cabin/master_drawer/master_drawer_session.dart';
import 'package:pharmed_client/core/hardware/cabin/master_drawer/master_drawer_stage.dart';
import 'package:pharmed_client/core/mixins/master_drawer_execution_mixin.dart';

/// Yalnızca stage + bildirim — mixin'in dinlediği yüzey.
class _FakeSession extends ChangeNotifier implements IMasterDrawerSession {
  MasterDrawerStage _stage = const MasterDrawerIdle();

  @override
  MasterDrawerStage get stage => _stage;

  void setStage(MasterDrawerStage stage) {
    _stage = stage;
    notifyListeners();
  }

  /// Stage değişmeden bildirim (Al-Ver değeri, çekili/itildi…).
  void ping() => notifyListeners();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Host extends ChangeNotifier with MasterDrawerExecutionMixin {
  _Host(this.drawerSession) {
    attachDrawerSession();
  }

  @override
  final IMasterDrawerSession drawerSession;

  int lidClosed = 0;
  int drawerClosed = 0;

  @override
  void onLidClosed() => lidClosed++;

  @override
  void onDrawerClosed() => drawerClosed++;
}

void main() {
  group('MasterDrawerExecutionMixin olay tetikleme (#465)', () {
    test('LidClosed yalnızca geçişte bir kez; sonraki bildirimler tekrar tetiklemez', () {
      final session = _FakeSession();
      final host = _Host(session);

      session.setStage(const MasterDrawerOpened());
      session.setStage(const MasterDrawerLidClosed());
      expect(host.lidClosed, 1);

      // Sıradaki avadanlık açılırken Al-Ver izlemesi sıfırlanır → bildirim.
      session.ping();
      session.ping();
      expect(host.lidClosed, 1);

      // Yeni avadanlık açılıp yerine itildi → yeni geçiş.
      session.setStage(const MasterDrawerOpeningLid());
      session.setStage(const MasterDrawerOpened());
      session.setStage(const MasterDrawerLidClosed());
      expect(host.lidClosed, 2);
    });

    test('Closed yalnızca geçişte', () {
      final session = _FakeSession();
      final host = _Host(session);
      session.setStage(const MasterDrawerClosed());
      session.ping();
      expect(host.drawerClosed, 1);
    });

    test('bildirimler stage değişmese de dinleyicilere iletilir', () {
      final session = _FakeSession();
      final host = _Host(session);
      var notified = 0;
      host.addListener(() => notified++);
      session.ping();
      expect(notified, 1);
    });
  });
}
