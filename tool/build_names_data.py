"""Build assets/data/names_of_allah.json from rn0x/Names_Of_Allah_Json (MIT).

Usage: python3 -I tool/build_names_data.py SOURCE_JSON OUT_JSON
Texts are copied verbatim; scholarly statements, footnote sources and page
references are intentionally dropped to keep the asset small.
"""
import json
import sys

src, out = sys.argv[1:3]
data = json.load(open(src, encoding='utf-8'))
assert sorted(d['id'] for d in data) == list(range(1, 100)), 'ids must be 1..99'


def ev(items):
    res = []
    for e in items or []:
        item = {'text': e['text']}
        if e.get('source'):
            item['source'] = e['source']
        res.append(item)
    return res


res = [{
    'id': d['id'],
    'name': d['name'],
    'nameArabic': d['name_arabic'],
    'meaning': d['meaning'],
    'explanation': d['explanation'],
    'quran': ev(d.get('quran_evidence')),
    'hadith': ev(d.get('hadith_evidence')),
    'related': list(d.get('related_names') or []),
} for d in sorted(data, key=lambda x: x['id'])]
json.dump(res, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
print(len(res), 'names')
