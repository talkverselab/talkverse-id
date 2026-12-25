import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/services/content_sync.dart';
import 'package:indo_universe/services/dialogue_service.dart';
import 'package:indo_universe/services/learner_prefs.dart';

Map<String, dynamic> _ep() => {
      'id': 'ep', 'title': 'T', 'scene': 'Ayu 와', 'speakers': {'A': '{name}', 'B': 'Ayu'}, 'genders': {'B': 'female'},
      'turns': [
        {'num': 1, 'speaker': 'A', 'id': 'Hai, Ayu!', 'ko': '안녕, 아유!'},
        {'num': 2, 'speaker': 'B', 'id': 'Hai.', 'ko': '안녕.'},
      ],
      'swap': {'for': 'female', 'scene': 'Amir 와', 'speakers': {'B': 'Amir'}, 'genders': {'B': 'male'}, 'turns': {'1': {'id': 'Hai, Amir!', 'ko': '안녕, 아미르!'}}},
    };
DialogueTurn _t(String tl) => DialogueTurn(num: 1, speaker: 'B', tl: tl, gloss: '', rd: '', ko: '새 뜻', note: '', tags: const []);
Dialogue _d({bool swapped = false}) => Dialogue(id: 'ep', region: 'R2', island: 'love', title: '', emoji: '', scene: '', speakers: const {}, genders: const {}, expressions: const [], turns: const [], swapped: swapped);

void main() {
  test('여자 학습자에게는 상대역이 바뀌고 남자 학습자에게는 그대로', () {
    final f = applySwap(_ep(), 'female'), m = applySwap(_ep(), 'male');
    expect(f['speakers'], {'A': '{name}', 'B': 'Amir'});
    expect(f['genders'], {'B': 'male'});
    expect(f['scene'], 'Amir 와');
    expect((f['turns'] as List).map((t) => t['id']), ['Hai, Amir!', 'Hai.']);
    expect((f['turns'] as List).map((t) => t['num']), [1, 2]);
    expect(m['speakers'], {'A': '{name}', 'B': 'Ayu'});
    expect(m['swapped'], isNull);
  });

  test('바꾼 상대역은 원래 상대의 녹음을 쓰지 않고, 학습자 줄은 쓴다', () {
    expect(_d(swapped: true).audioId('B'), 'ep_swap');
    expect(_d(swapped: true).audioId('A'), 'ep');
    expect(_d().audioId('B'), 'ep');
  });

  test('녹음 뒤 고친 줄은 옛 녹음의 글이 아니라 원고를 보인다', () {
    final cs = ContentSync.instance, old = cs.audioIndex;
    addTearDown(() => cs.audioIndex = old);
    LearnerPrefs.gender.value = 'male';
    cs.audioIndex = {'ep': {1: {'m': const AudioLine('k', 1, 'Hai Alex, apa khabar?', '', 'r', '옛 뜻')}}};
    expect(_d().view(_t('Hai {name}, apa khabar?')).tl, 'Hai Alex, apa khabar?'); // 같은 줄 → 이름이 들어간 글
    expect(_d().view(_t('Hai {name}, dah makan?')).tl, 'Hai {name}, dah makan?'); // 고친 줄 → 원고
    expect(_d().view(_t('Hai Alex, apa khabar?')).ko, '새 뜻'); // 이름 자리가 없으면 늘 원고
  });
}
