"""Sinh backend/db/seed-data.js từ lib/data/exhibition.dart.

Chạy từ gốc repo, khi exhibition.dart thay đổi:

    pip3 install pillow
    python3 backend/scripts/gen_seed.py > backend/db/seed-data.js

Đo kích thước thật của từng ảnh bìa (contract bắt buộc imageWidth/imageHeight).
"""
import json
import re
import sys

from PIL import Image

src = open('lib/data/exhibition.dart', encoding='utf-8').read()
body = src[src.index('const marques = <Marque>['):src.index('/// Doors in the order')]
waiting = re.search(r"const _waitingLine = '([^']+)';", src).group(1)


def dstr(s):
    """Ghép một hoặc nhiều chuỗi Dart liền nhau ('...' hoặc "...")."""
    parts = re.findall(r"'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\"", s)
    return ''.join(a or b for a, b in parts).replace("\\'", "'")


wings = []
for b in re.split(r"\n  Marque\(", body)[1:]:
    works = []
    works_part = b.split('works: [', 1)[1] if 'works: [' in b else ''
    for wm in re.finditer(r"Work\((.*?)\)(?:,|\])", works_part, re.S):
        w = wm.group(1)
        model = dstr(re.search(r"model:\s*((?:'[^']*'|\"[^\"]*\"))", w).group(1))
        year = int(dstr(re.search(r"year:\s*('[^']*')", w).group(1)))
        slug = dstr(re.search(r"slug:\s*('[^']*')", w).group(1))
        nm = re.search(r"note:\s*((?:\s*(?:'(?:[^'\\]|\\.)*'|\"(?:[^\"\\]|\\.)*\"))+)", w)
        cover = f'assets/collections/cars/{slug}-1.jpg'
        plate = f'assets/collections/cars/{slug}-2.jpg'
        width, height = Image.open(cover).size
        plate_w, plate_h = Image.open(plate).size
        works.append(dict(
            model=model, year=year, slug=slug, image=cover, w=width, h=height,
            plate=plate, plateW=plate_w, plateH=plate_h,
            note=dstr(nm.group(1)) if nm else None,
        ))
    line_raw = re.search(r"\n    line: (.+?),\n", b).group(1)
    door = re.search(r"doorImage: ('[^']*')", b)
    accent = re.search(r"accent: 0x([0-9A-Fa-f]{8}|[0-9A-Fa-f]{6}),", b)
    wings.append(dict(
        slug=dstr(re.search(r"slug: ('[^']*')", b).group(1)),
        name=dstr(re.search(r"name: ('[^']*')", b).group(1)),
        country=dstr(re.search(r"country: ('[^']*')", b).group(1)),
        tier=re.search(r"tier: MarqueTier\.(\w+)", b).group(1),
        logo=dstr(re.search(r"logo: ('[^']*')", b).group(1)),
        logoHasColour='preserveLogoColor: true' in b,
        door=dstr(door.group(1)) if door else None,
        line=waiting if line_raw.strip() == '_waitingLine' else dstr(line_raw),
        grammar=re.search(r"grammar: RoomGrammar\.(\w+)", b).group(1),
        # Màu đường kẻ của hãng, dạng #RRGGBB; None thì app dùng màu mặc định.
        accent=('#' + accent.group(1)[-6:].upper()) if accent else None,
        works=works,
    ))

# Cùng thứ tự với alphabeticalMarques(): bộ sưu tập mở A–Z, rồi Private A–Z.
key = lambda w: w['name'].lower()  # noqa: E731
ordered = sorted([w for w in wings if w['tier'] != 'boutique'], key=key) + \
    sorted([w for w in wings if w['tier'] == 'boutique'], key=key)
for w in ordered:
    for k in w['works']:
        k['alt'] = f"{w['name']} {k['model']}"

print('// TỰ SINH từ lib/data/exhibition.dart (nhánh develop) — đừng sửa tay.')
print('// Thứ tự giống alphabeticalMarques(): bộ sưu tập mở A–Z, rồi Private A–Z.')
print('// Kích thước ảnh là kích thước thật của file. Đường dẫn tương đối với gốc repo.')
print('// Sinh lại: python3 backend/scripts/gen_seed.py > backend/db/seed-data.js')
print()
print('export const wings = ' + json.dumps(ordered, ensure_ascii=False, indent=2) + ';')
print('''
// Tài khoản demo. App chưa có màn đăng ký, nên tài khoản được tạo sẵn
// (thêm tài khoản khác bằng: npm run create-user).
export const collectors = [
  { email: 'alex@example.com', displayName: 'Alex Morgan', password: 'raveno2026', boutiqueAccess: false },
  { email: 'vip@example.com', displayName: 'Private Member', password: 'raveno2026', boutiqueAccess: true },
];''')
print(f'{len(ordered)} wings, {sum(len(w["works"]) for w in ordered)} works', file=sys.stderr)
