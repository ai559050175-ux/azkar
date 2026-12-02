"""Build assets/data/ruqyah/* from the app's Quran files and hadith-api files.

Usage: python3 -I tool/build_ruqyah_data.py QURAN_AYAHS_DIR HADITH_DIR OUT_DIR
HADITH_DIR holds bukhari-<n>.json (fawazahmed0/hadith-api, Unlicense) and
muslim-sec39.json (the Book of Greetings section). Texts are copied as they are;
the only change is removing the invisible U+200E/U+200F direction marks.
"""
import json
import os
import sys

ayahs_dir, hadith_dir, out = sys.argv[1:4]
AR = '٠١٢٣٤٥٦٧٨٩'


def ar(n):
    return ''.join(AR[int(c)] for c in str(n))


def clean(t):
    return t.replace('‏', '').replace('‎', '').strip()


def ayahs(surah):
    return json.load(open(os.path.join(ayahs_dir, f'{surah:03d}.json'), encoding='utf-8'))


def rng(surah, a, b):
    items = [x for x in ayahs(surah) if a <= x['n'] <= b]
    assert [x['n'] for x in items] == list(range(a, b + 1)), (surah, a, b)
    return ' '.join(f"{x['text']} ﴿{ar(x['n'])}﴾" for x in items)


surahs = {s['number']: s['nameAr'] for s in json.load(
    open(os.path.join(ayahs_dir, '..', 'surahs.json'), encoding='utf-8'))}


def src(surah, a, b):
    where = f'الآية {ar(a)}' if a == b else f'الآيات {ar(a)}–{ar(b)}'
    return f'سورة {surahs[surah]} · {where}'


quran = [
    ('الفاتحة', 1, 1, 7),
    ('آية الكرسي', 2, 255, 255),
    ('آخر آيتين من سورة البقرة', 2, 285, 286),
    ('سورة الإخلاص', 112, 1, 4),
    ('سورة الفلق', 113, 1, 5),
    ('سورة الناس', 114, 1, 6),
    ('آيات إبطال السحر · سورة الأعراف', 7, 117, 122),
    ('آيات إبطال السحر · سورة يونس', 10, 81, 82),
    ('آيات إبطال السحر · سورة طه', 20, 69, 69),
]
q = [{'id': f'quran_{i + 1}', 'title': t, 'text': rng(s, a, b), 'source': src(s, a, b)}
     for i, (t, s, a, b) in enumerate(quran)]


def bukhari(n):
    d = json.load(open(os.path.join(hadith_dir, f'bukhari-{n}.json'), encoding='utf-8'))
    h = d['hadiths'][0]
    assert h['hadithnumber'] == n
    return clean(h['text'])


muslim_sec = json.load(open(os.path.join(hadith_dir, 'muslim-sec39.json'), encoding='utf-8'))['hadiths']


def muslim(n):
    hs = [h for h in muslim_sec if int(float(h['arabicnumber'])) == n and float(h['arabicnumber']) == n]
    assert len(hs) == 1, n
    return clean(hs[0]['text'])


sunnah_spec = [
    ('دعاء «اللهم رب الناس أذهب الباس»', 'البخاري', 5743, bukhari),
    ('دعاء عيادة المريض «أذهب الباس رب الناس»', 'البخاري', 5675, bukhari),
    ('قراءة الإخلاص والمعوذتين والنفث قبل النوم', 'البخاري', 5017, bukhari),
    ('قراءة المعوذات والنفث عند الاشتكاء', 'البخاري', 5016, bukhari),
    ('رقية الفاتحة (حديث أبي سعيد)', 'البخاري', 5736, bukhari),
    ('رقية جبريل للنبي ﷺ', 'مسلم', 2186, muslim),
    ('عرض الرقى وأن لا بأس بها ما لم يكن فيها شرك', 'مسلم', 2200, muslim),
    ('وضع اليد على موضع الألم والدعاء', 'مسلم', 2202, muslim),
]
s = [{'id': f'sunnah_{b}_{n}'.replace('البخاري', 'bukhari').replace('مسلم', 'muslim'),
      'title': t, 'text': fn(n), 'source': f'صحيح {b}، حديث رقم {ar(n)}'}
     for t, b, n, fn in sunnah_spec]

os.makedirs(out, exist_ok=True)
for name, data in (('quran_ruqyah.json', q), ('sunnah_ruqyah.json', s)):
    json.dump(data, open(os.path.join(out, name), 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1)
json.dump([
    {'id': 'quran', 'title': 'رقية من القرآن', 'file': 'quran_ruqyah.json', 'available': True},
    {'id': 'sunnah', 'title': 'رقية من السنة', 'file': 'sunnah_ruqyah.json', 'available': True},
], open(os.path.join(out, 'index.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(q), 'quran items,', len(s), 'sunnah items')
