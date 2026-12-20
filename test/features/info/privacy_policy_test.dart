import 'package:dali_alsham/features/info/presentation/info_texts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('privacy policy includes all 19 sections in Arabic and English', () {
    expect(AppInfoTexts.privacyLastUpdated, '19/12/2026');
    expect(AppInfoTexts.lastUpdated, '28/11/2026');
    expect(AppInfoTexts.privacyAr, hasLength(19));
    expect(AppInfoTexts.privacyEn, hasLength(19));
    for (var i = 0; i < 19; i++) {
      expect(AppInfoTexts.privacyAr[i].title, startsWith('${i + 1}.'));
      expect(AppInfoTexts.privacyEn[i].title, startsWith('${i + 1}.'));
      expect(AppInfoTexts.privacyAr[i].body, isNotEmpty);
      expect(AppInfoTexts.privacyEn[i].body, isNotEmpty);
    }
  });

  test('privacy policy preserves the supplied contact and consent details', () {
    expect(AppInfoTexts.privacyAr[1].body, contains('بموافقة ولي الأمر'));
    expect(AppInfoTexts.privacyEn[1].body, contains('guardian’s consent'));
    expect(AppInfoTexts.privacyAr[14].body, contains('+9639989966560'));
    expect(AppInfoTexts.privacyEn[14].body, contains('+9639989966560'));
    expect(AppInfoTexts.privacyAr.last.body, contains('info@dalildimashq.com'));
    expect(AppInfoTexts.privacyEn.last.body, contains('info@dalildimashq.com'));
  });
}
