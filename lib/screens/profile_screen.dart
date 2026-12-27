import '../core/lang.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../core/l10n.dart';
import '../embed.dart' show switchLanguage;
import '../widgets/legal_links.dart';

import 'about_screen.dart';
import '../widgets/usage_rate_tile.dart';
import 'ui_lang_select_screen.dart';
import 'login_screen.dart';
import 'sync_screen.dart';

import '../core/constants.dart';
import '../core/pane.dart';
import '../core/theme.dart';
import '../data/account.dart';
import '../data/entitlement.dart';
import '../data/purchase.dart';
import '../services/content_sync.dart';
import '../services/learner_prefs.dart';
import '../widgets/indo_decor.dart';
import '../widgets/reading_toggle.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((i) {
      if (mounted) setState(() => _version = '${i.version} · ${trf('빌드 {0}', [i.buildNumber])}');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gading,
      appBar: AppBar(title: const Text('프로필')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.merahDeep, AppColors.merah],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.emas, width: 1.5),
            ),
            child: const Row(
              children: [
                BadgeStamp(text: Lang.badge, size: 60),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('학습자',
                          style: TextStyle(
                            color: AppColors.gading,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          )),
                      SizedBox(height: 4),
                      Text(Lang.ko,
                          style: TextStyle(
                            color: AppColors.emasBright,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // 학습자 프로필(일본어앱 learner_prefs) — 이름 → 회화의 {name} 자리, 성별 → 학습자 목소리(새 회화 구조부터)
          const _SectionTitle('학습자'),
          const SizedBox(height: 8),
          ValueListenableBuilder<String>(
            valueListenable: LearnerPrefs.name,
            builder: (context, name, _) => ValueListenableBuilder<String>(
              valueListenable: LearnerPrefs.gender,
              builder: (context, gender, _) => _Box(
                child: Column(children: [
                  ListTile(
                    leading: _leadIcon(Icons.badge_outlined),
                    title: const Text('이름', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(name.isNotEmpty ? '$name — 회화 속 「나」로 나와요' : '정하지 않음 — 회화에서 「${LearnerPrefs.koName(LearnerPrefs.displayName)}」로 보여요',
                        style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                    trailing: const Icon(Icons.edit_outlined, color: AppColors.merah, size: 18),
                    onTap: () => _editName(context),
                  ),
                  Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                  ListTile(
                    leading: _leadIcon(gender == 'female' ? Icons.face_3 : Icons.face),
                    title: const Text('성별', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(gender == 'female' ? '여성 — 탭하면 남성' : '남성 — 탭하면 여성',
                        style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                    onTap: () => LearnerPrefs.setGender(gender == 'female' ? 'male' : 'female'),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _SectionTitle('계정'),
          const SizedBox(height: 8),
          _account(),
          ValueListenableBuilder<Map<String, dynamic>?>(valueListenable: Account.user, builder: (_, u, _) => UsageRateTile(key: ValueKey(u == null))),
          const SizedBox(height: 8),
          _Box(
            child: Column(
              children: [
                ListTile(
                  leading: _leadIcon(Icons.workspace_premium_outlined),
                  title: const Text('이용권', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(Entitlement.premium ? '보유 중' : '1개월·3개월·1년·평생 · 구매 또는 이전 구매 복원',
                      style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
                  onTap: () => Entitlement.showPaywall(context),
                ),
                Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                ListTile(
                  leading: _leadIcon(Icons.restore),
                  title: const Text('구매 복원', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: ValueListenableBuilder<String?>(
                    valueListenable: Purchase.status,
                    builder: (_, st, _) => Text(
                        switch (st) {
                          'pending' => '확인 중…',
                          'restored' => '복원했습니다',
                          'nothing' => '복원할 구매가 없습니다',
                          _ => '이전에 산 이용권을 이 기기에서 다시 엽니다',
                        },
                        style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                  ),
                  onTap: () => Purchase.restore(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _SectionTitle('설정'),
          const SizedBox(height: 8),
          // 통합 앱(Talkverse)에서만: 다른 언어로(2026-11-09 EMBED_GUIDE §6)
          if (switchLanguage != null) ...[
            _Box(
              child: ListTile(
                leading: _leadIcon(Icons.swap_horiz),
                title: const Text('다른 언어 배우기', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Talkverse 의 다른 언어로 이동', style: TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
                onTap: switchLanguage,
              ),
            ),
            const SizedBox(height: 8),
          ],
          _Box(
            child: ListTile(
              key: const ValueKey('ui-lang'),
              leading: _leadIcon(Icons.language),
              title: const Text('화면 언어', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${UiLang.nameOf(UiLang.code)} — ${UiLang.tr('탭해서 변경')}', style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
              trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
              onTap: () => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const UiLangSelectScreen())),
            ),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<bool>(
            valueListenable: LearnerPrefs.reading,
            builder: (context, on, _) => _Box(
              child: SwitchListTile(
                secondary: _leadIcon(Icons.translate),
                title: const Text('독음 표시', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('회화 문장 아래 한글 읽기', style: TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                value: on,
                onChanged: (_) => ReadingToggle.toggle(context),
              ),
            ),
          ),
          // 「나중에」로 남은 그림·음성 이어 받기 — 다 받았으면 안 보인다(uk 12-25)
          if (ContentSync.instance.estimate case (final n, final mb) when n > 0) ...[
            const SizedBox(height: 8),
            _Box(
              child: ListTile(
                key: const ValueKey('art-download'),
                leading: _leadIcon(Icons.download_outlined),
                title: const Text('그림·음성 내려받기', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(trf('그림·음성 {0}개 · 약 {1}MB', [n, mb]), style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
                onTap: () async {
                  await Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const SyncScreen()));
                  if (mounted) setState(() {});
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
          const _SectionTitle('정보'),
          const SizedBox(height: 8),
          _Box(
            child: Column(
              children: [
                ListTile(
                  leading: _leadIcon(Icons.menu_book_outlined),
                  title: const Text('앱 소개', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.kayu)),
                  subtitle: const Text('절벽구간 — 단어를 나누는 기준', style: TextStyle(color: AppColors.kayuLight, fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
                  onTap: () => openPane(context, (_) => const AboutScreen()),
                ),
                Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                ListTile(
                  leading: _leadIcon(Icons.gavel_outlined),
                  title: const Text('이용약관', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.kayu)),
                  subtitle: const Text('talkverse.uk/terms', style: TextStyle(color: AppColors.kayuLight, fontSize: 11)),
                  trailing: const Icon(Icons.open_in_new, color: AppColors.merah, size: 16),
                  onTap: () => Legal.open(Legal.terms),
                ),
                Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                ListTile(
                  leading: _leadIcon(Icons.privacy_tip_outlined),
                  title: const Text('개인정보처리방침', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.kayu)),
                  subtitle: const Text('talkverse.uk/talkverse/${Lang.code}/privacy', style: TextStyle(color: AppColors.kayuLight, fontSize: 11)),
                  trailing: const Icon(Icons.open_in_new, color: AppColors.merah, size: 16),
                  onTap: () => Legal.open(Legal.privacy),
                ),
                Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                ListTile(
                  leading: _leadIcon(Icons.description_outlined),
                  title: const Text('라이선스', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.kayu)),
                  subtitle: const Text('오픈소스 패키지', style: TextStyle(color: AppColors.kayuLight, fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
                  onTap: () => showLicensePage(context: context, applicationName: AppInfo.appName),
                ),
                Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                _infoTile(Icons.info_outline, '앱 버전', _version), // 개발용 「scaffold」 대신 실제 버전·빌드 번호(uk 리뷰 12-10)
                Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                _infoTile(Icons.copyright, '저작권', '${AppInfo.appName} · ${AppInfo.year}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SoftDivider(),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Sedikit demi sedikit, lama-lama menjadi bukit',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.kayuLight, fontSize: 11, letterSpacing: 1.5),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text('티끌 모아 태산',
                style: TextStyle(color: AppColors.kayuLight, fontSize: 11, letterSpacing: 4)),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final c = TextEditingController(text: LearnerPrefs.name.value);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('이름'),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: '회화에서 불릴 이름')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('저장')),
        ],
      ),
    );
    if (v != null) await LearnerPrefs.setName(v);
  }

  /// Talkverse 계정 — 로그인 전: 로그인 칸 / 로그인 후: 이름·이메일, 로그아웃, 계정 삭제(스토어 심사 요구). 로그인은 선택.
  Widget _account() => ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: Account.user,
        builder: (context, u, _) => _Box(
          child: u == null
              ? ListTile(
                  leading: _leadIcon(Icons.account_circle_outlined),
                  title: const Text('로그인', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Talkverse 계정 하나로 모든 앱에서 (선택)',
                      style: TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.merah, size: 18),
                  onTap: () => LoginScreen.open(context),
                )
              : Column(children: [
                  ListTile(
                    leading: _leadIcon(Icons.account_circle),
                    title: Text((u['display_name'] as String?) ?? '이름 없음', style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: u['email'] == null
                        ? null
                        : Text(u['email'] as String, style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                  ),
                  Container(height: 0.5, color: AppColors.emas.withValues(alpha: 0.3)),
                  ListTile(
                    leading: _leadIcon(Icons.logout),
                    title: const Text('로그아웃'),
                    onTap: () => Account.signOut(),
                  ),
                  ListTile(
                    leading: _leadIcon(Icons.person_remove_outlined),
                    title: const Text('계정 삭제'),
                    onTap: () => _confirmDelete(context),
                  ),
                ]),
        ),
      );

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('계정을 삭제할까요?'),
        content: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Talkverse 계정과 이름·이메일·로그인 정보가 지워지고 모든 기기에서 로그아웃됩니다. 이 기기의 학습 기록은 그대로 남습니다. 되돌릴 수 없습니다.'),
          SizedBox(height: 10),
          // 외부 리뷰 12-13 — 계정을 지워도 스토어 구독은 이어진다
          Text('계정을 지워도 구독은 해지되지 않습니다. 구독은 App Store·Google Play 에서 따로 해지해 주세요.', style: TextStyle(fontWeight: FontWeight.w700)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('삭제', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Account.deleteAccount();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('삭제하지 못했습니다. 네트워크를 확인하고 다시 시도해 주세요.')));
      }
    }
  }


  Widget _leadIcon(IconData icon) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.merah.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.merah, width: 0.8),
        ),
        child: Icon(icon, color: AppColors.merah, size: 18),
      );

  Widget _infoTile(IconData icon, String title, String subtitle) => ListTile(
        leading: _leadIcon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.kayu)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppColors.kayuLight, fontSize: 11)),
      );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 15,
        color: AppColors.kayu,
        letterSpacing: 2,
      ));
}

/// 흰 상자(테두리·둥근 모서리). ListTile 의 눌림 효과가 보이도록 Material 로 그린다(DecoratedBox 위 ListTile 은 효과가 가려진다는 Flutter 경고).
class _Box extends StatelessWidget {
  final Widget child;
  const _Box({required this.child});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.emas.withValues(alpha: 0.5))),
        child: child,
      );
}
