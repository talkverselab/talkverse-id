import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:indo_universe/data/purchase.dart';

/// 안드로이드에서 구독 기간을 바꿀 때 옛 구독을 넘기는가(이중 구독 방지, 2026-12-25).
GooglePlayPurchaseDetails _p(String id, {int time = 0, PurchaseStateWrapper state = PurchaseStateWrapper.purchased}) =>
    GooglePlayPurchaseDetails.fromPurchase(PurchaseWrapper(
      orderId: 'o_$id', packageName: 'p', purchaseTime: time, purchaseToken: 't_$id', signature: 's', products: [id],
      isAutoRenewing: true, originalJson: '{}', isAcknowledged: true, purchaseState: state)).first;

void main() {
  setUp(() => Purchase.lang = 'id');

  test('월 → 연: 옛 월 구독을 넘긴다 — 처음 산 지 오래된(자동 갱신된) 구독도', () {
    final old = _p('lang_id_1m', time: DateTime(2025, 1, 1).millisecondsSinceEpoch);
    expect(Purchase.subToReplace('lang_id_1y', [old])?.productID, 'lang_id_1m');
  });

  test('넘기지 않는 것 — 같은 상품·다른 언어·종합·평생·결제 대기', () {
    expect(Purchase.subToReplace('lang_id_1y', const []), isNull);
    expect(Purchase.subToReplace('lang_id_1y', [_p('lang_id_1y')]), isNull);
    expect(Purchase.subToReplace('lang_id_1y', [_p('lang_ms_1m'), _p('all_1y'), _p('lang_id_life')]), isNull);
    expect(Purchase.subToReplace('lang_id_1y', [_p('lang_id_1m', state: PurchaseStateWrapper.pending)]), isNull);
    expect(Purchase.subToReplace('lang_id_life', [_p('lang_id_1m')]), isNull);
    expect(Purchase.subToReplace('all_1y', [_p('lang_id_1m')]), isNull);
  });

  test('둘이면 가장 최근 것', () {
    expect(Purchase.subToReplace('lang_id_1y', [_p('lang_id_1m', time: 1), _p('lang_id_3m', time: 2)])?.productID, 'lang_id_3m');
  });

  test('갱신된 안드로이드 구독 — 처음 산 지 1년이 지났어도 Play 가 돌려주면 열려 있다', () {
    final now = DateTime.now().millisecondsSinceEpoch, old = DateTime.now().subtract(const Duration(days: 400)).millisecondsSinceEpoch;
    final exp = Purchase.expiryOf('lang_id_1m', _p('lang_id_1m', time: old));
    expect(exp, greaterThan(now + const Duration(days: 2).inMilliseconds));
    expect(exp, lessThan(now + const Duration(days: 4).inMilliseconds));
    expect(Purchase.expiryOf('lang_id_1y', _p('lang_id_1y', time: now)), greaterThan(now + const Duration(days: 360).inMilliseconds)); // 새로 산 연 구독은 그대로 1년
    expect(Purchase.expiryOf('lang_id_life', _p('lang_id_life', time: old)), 0);
  });

  test('프로 ↔ 프로+시험도 바꾸기로 넘긴다', () {
    expect(Purchase.subToReplace('lang_id_exam_1y', [_p('lang_id_1m')])?.productID, 'lang_id_1m');
    expect(Purchase.subToReplace('lang_id_1y', [_p('lang_id_exam_1m')])?.productID, 'lang_id_exam_1m');
  });

  test('새 구독이 들어오면 이 언어의 옛 구독만 지운다', () {
    const have = {'lang_id_1m': 5, 'lang_id_exam_1m': 6, 'lang_id_life': 0, 'all_1y': 7, 'lang_ms_1m': 8};
    expect(Purchase.dropOldSubs(have, 'lang_id_1y'), {'lang_id_life': 0, 'all_1y': 7, 'lang_ms_1m': 8});
    expect(Purchase.dropOldSubs(have, 'lang_id_life'), have);
  });
}
