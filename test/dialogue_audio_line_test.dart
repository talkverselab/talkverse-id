import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/services/content_sync.dart';
import 'package:indo_universe/services/dialogue_audio.dart';

void main() {
  test('녹음 대사 ↔ 원고 줄 비교', () {
    expect(sameLine('Selamat pagi, Pak!', 'Selamat pagi, Pak.'), isTrue);
    expect(sameLine('Halo, Dewi.', 'Halo, {name}.'), isTrue);
    expect(sameLine('Selamat pagi, Pak!', 'Selamat siang, Pak.'), isFalse);
    expect(sameLine('', 'apa saja'), isTrue);
  });

  test('L0 문장: 음성 목록의 l0_ 줄을 문장 글자로 찾는다(없으면 null → 기기 TTS)', () {
    final cs = ContentSync.instance;
    final old = cs.audioIndex;
    addTearDown(() => cs.audioIndex = old);
    cs.audioIndex = {
      'l0_day1': {
        1: {'m': AudioLine('audio/l0_day1/1_m.mp4?v=1', 900, 'Apa kabar?', '', '', ''), 'f': AudioLine('audio/l0_day1/1_f.mp4?v=1', 900, 'Apa kabar?', '', '', '')},
        2: {'f': AudioLine('audio/l0_day1/2_f.mp4?v=1', 900, 'Sampai nanti!', '', '', '')},
      },
      'r1_love_a1': {1: {'m': AudioLine('audio/r1/1_m.mp4?v=1', 900, 'Terima kasih banyak.', '', '', '')}},
    };
    expect(DialogueAudio.instance.sentenceLine('Apa kabar?')?.key, contains('1_m')); // 학습자 기본 = 남성 판
    expect(DialogueAudio.instance.sentenceLine('Sampai nanti!')?.key, contains('2_f')); // 내 판이 없으면 다른 판
    expect(DialogueAudio.instance.sentenceLine('Terima kasih banyak.'), isNull); // 회화 편의 줄은 쓰지 않음
    expect(DialogueAudio.instance.sentenceLine('Belum, nanti saja.'), isNull);
  });
}
