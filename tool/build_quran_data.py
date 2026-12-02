"""Build assets/data/quran from Tanzil files (quran-uthmani.txt + quran-data.xml).

Usage: python3 -I tool/build_quran_data.py TEXT_TXT METADATA_XML OUT_DIR
Texts are copied from Tanzil; nothing is typed by hand. The only transformation:
Tanzil prefixes ayah 1 of every surah except 1 and 9 with the bismillah; that prefix
is removed here because the reader shows the bismillah as a separate header
(its text is surah 1 ayah 1).
"""
import json
import os
import sys
import xml.etree.ElementTree as ET

text_path, meta_path, out = sys.argv[1:4]

ayahs = {}
for line in open(text_path, encoding='utf-8'):
    p = line.rstrip('\n').split('|', 2)
    if len(p) == 3 and p[0].isdigit():
        ayahs.setdefault(int(p[0]), []).append({'n': int(p[1]), 'text': p[2]})

def strip_marks(t):
    return ''.join(c for c in t if not (0x064B <= ord(c) <= 0x065F
                                        or ord(c) == 0x0670
                                        or 0x06D6 <= ord(c) <= 0x06ED))


bismillah = ayahs[1][0]['text']
for n, items in ayahs.items():
    if n not in (1, 9):
        words = items[0]['text'].split(' ', 4)
        assert strip_marks(' '.join(words[:4])) == strip_marks(bismillah), n
        items[0]['text'] = words[4]

# Tanzil spells surah 14 without the hamza; use the standard spelling.
NAME_FIXES = {14: 'إبراهيم'}

surahs = []
for s in ET.parse(meta_path).getroot().iter('sura'):
    n = int(s.get('index'))
    count = int(s.get('ayas'))
    assert len(ayahs[n]) == count, (n, len(ayahs[n]), count)
    assert [a['n'] for a in ayahs[n]] == list(range(1, count + 1)), n
    surahs.append({'number': n, 'nameAr': NAME_FIXES.get(n, s.get('name')),
                   'ayahCount': count, 'isMakki': s.get('type') == 'Meccan'})

os.makedirs(os.path.join(out, 'ayahs'), exist_ok=True)
json.dump(surahs, open(os.path.join(out, 'surahs.json'), 'w', encoding='utf-8'),
          ensure_ascii=False, indent=1)
for n, items in ayahs.items():
    json.dump(items, open(os.path.join(out, 'ayahs', f'{n:03d}.json'), 'w',
                          encoding='utf-8'), ensure_ascii=False)
print(len(surahs), 'surahs,', sum(len(v) for v in ayahs.values()), 'ayahs')
