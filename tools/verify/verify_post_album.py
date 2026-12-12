# -*- coding: utf-8 -*-
"""[포스트 앨범 관리] 등록 검증 — 기획서 261207 3-1 (`PUT /posts/album`).

규칙
  1. 보낸 목록이 곧 슬롯 순서다. **첫 칸 = 메인(TOP)**
  2. 순서만 바꾸거나 더하기만 하면 삭제 횟수를 안 쓴다. 빠진(교체 포함) 장수만큼 하루 3회에서 깐다
  3. 횟수가 모자라면 409 `POST_REPLACE_*` — 아무것도 안 바뀐다
  4. 장수는 **무료·유료 모두 9장까지**(기획서 261207 12-12 다시 저장 3-1) — 다른 건 남에게 보이는 장수뿐
  5. 남의 사진 · 남의 저장 키 · 같은 사진 두 번 · 둘 다/둘 다 없음은 막힌다
  6. 사진이 들어오면 공개된다([포스트 공유하기]가 없어졌다)
  7. 무료는 남에게 슬롯 앞 두 장만(`publicPhotos` 2) — 메인이 첫 장, 그 뒤 칸은 잠김

사진 행은 DB에 직접 넣는다(파일 없음). 새 사진은 업로드 URL만 받아 키를 쓴다(서버는 파일 존재를 안 본다).

실행: python tools/verify/verify_post_album.py   (VERIFY_BASE로 8081 등을 가리킬 수 있다)
"""
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])
from _common import Checks, call, clear_ties, login, scalar, session_date, sql  # noqa: E402

check = Checks()

to, owner = login('verify-album-owner')
tv, viewer = login('verify-album-viewer')
tx, other = login('verify-album-other')
clear_ties([owner, viewer, other])
for tok, nick in ((to, 'valbO'), (tv, 'valbV'), (tx, 'valbX')):
    call('POST', '/profile', tok,
         {'nickname': nick, 'birthYear': 2000, 'gender': 'FEMALE', 'country': 'KR'})
print('  owner=%s  viewer=%s' % (owner, viewer))

day = session_date()
post_id = 'valb-' + owner[:8]


def reset():
    sql("DELETE FROM post_photos WHERE user_id IN ('%s','%s')" % (owner, other))
    sql("DELETE FROM posts WHERE user_id IN ('%s','%s') AND session_date = '%s'" % (owner, other, day))


def album_pass(user_id, on):
    sql("DELETE FROM user_entitlements WHERE user_id = '%s' AND kind = 'ALBUM_PASS'" % user_id)
    if on:
        sql("INSERT INTO user_entitlements (user_id, kind, source, started_at, expires_at) "
            "VALUES ('%s','ALBUM_PASS','STORE', NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 1 DAY)" % user_id)


def pid(n):
    return '%s-p%d' % (post_id, n)


def add_rows(ns):
    for i, n in enumerate(ns):
        sql("INSERT INTO post_photos (id, post_id, user_id, storage_key, order_idx, created_at) "
            "VALUES ('%s','%s','%s','verify/%s.jpg', %d, NOW())" % (pid(n), post_id, owner, pid(n), i))


def new_key():
    st, body = call('POST', '/posts/photos:upload-url', to)
    assert st == 200, (st, body)
    return body['storageKey']


def me():
    st, body = call('GET', '/posts/me', to)
    assert st == 200, (st, body)
    return body


def ids(body):
    return [p['id'] for p in body['photos']]


def save(items, tok=None):
    return call('PUT', '/posts/album', tok or to, {'items': items})


# ── 준비: 유료, 사진 0·1·2(order 0·1·2), 공개 안 됨 ──
reset()
album_pass(owner, True)
album_pass(viewer, True)  # 보는 쪽 열람 제한(무료는 메인 1장)이 안 끼게
sql("INSERT INTO posts (id, user_id, session_date, content_updated_at) VALUES ('%s','%s','%s', NOW())"
    % (post_id, owner, day))
add_rows([0, 1, 2])

print('\n[순서] order_idx 오름차순이 슬롯 순서, 메인이 없으면 첫 칸')
b = me()
check('슬롯 [0,1,2]', ids(b) == [pid(0), pid(1), pid(2)], ids(b))
check('메인 = 0', b['mainPhotoId'] == pid(0), b['mainPhotoId'])
left = b['replaceRemaining']

print('\n[순서만 바꾸기] 횟수 안 씀 · 첫 칸이 TOP · 공개된다')
st, _ = save([{'photoId': pid(2)}, {'photoId': pid(0)}, {'photoId': pid(1)}])
check('200', st == 200, st)
b = me()
check('슬롯 [2,0,1]', ids(b) == [pid(2), pid(0), pid(1)], ids(b))
check('메인 = 2', b['mainPhotoId'] == pid(2), b['mainPhotoId'])
check('삭제 횟수 그대로', b['replaceRemaining'] == left, (b['replaceRemaining'], left))
check('공개됨', b['published'] is True, b['published'])

print('\n[바뀐 것 없음] 갱신 시각을 안 찍는다')
sql("UPDATE posts SET content_updated_at = '2000-01-01 00:00:00' WHERE id = '%s'" % post_id)
st, _ = save([{'photoId': pid(2)}, {'photoId': pid(0)}, {'photoId': pid(1)}])
check('200', st == 200, st)
check('content_updated_at 그대로',
      str(scalar("SELECT content_updated_at FROM posts WHERE id = '%s'" % post_id)).startswith('2000'))

print('\n[교체] 1을 빼고 새 사진 → 1회 씀')
k = new_key()
st, _ = save([{'photoId': pid(2)}, {'storageKey': k}, {'photoId': pid(0)}])
check('200', st == 200, st)
b = me()
check('3장 · 새 사진이 2번 칸', len(b['photos']) == 3 and b['photos'][1]['id'] not in (pid(0), pid(1), pid(2)),
      ids(b))
check('1번 사진은 지워짐', pid(1) not in ids(b))
check('삭제 횟수 1 줄어듦', b['replaceRemaining'] == left - 1, (b['replaceRemaining'], left))
new_id = b['photos'][1]['id']

print('\n[막힘] 잘못된 요청은 아무것도 안 바꾼다')
st, body = save([{'photoId': pid(2), 'storageKey': k}])
check('둘 다 → 400', st == 400, (st, body))
st, body = save([{}])
check('둘 다 없음 → 400', st == 400, (st, body))
st, body = save([{'photoId': pid(2)}, {'photoId': pid(2)}])
check('같은 사진 두 번 → 403', st == 403 and (body or {}).get('code') == 'POST_PHOTO_NOT_MINE', (st, body))
st, body = save([{'storageKey': 'posts/%s/x.jpg' % other}])
check('남의 저장 키 → 403', st == 403, (st, body))
sql("INSERT INTO posts (id, user_id, session_date) VALUES ('valb-x-%s','%s','%s')" % (other[:8], other, day))
sql("INSERT INTO post_photos (id, post_id, user_id, storage_key, order_idx, created_at) "
    "VALUES ('valb-x-p','valb-x-%s','%s','verify/x.jpg', 0, NOW())" % (other[:8], other))
st, body = save([{'photoId': 'valb-x-p'}])
check('남의 사진 → 403', st == 403, (st, body))
check('그대로 3장', ids(me()) == [pid(2), new_id, pid(0)], ids(me()))

print('\n[횟수 부족] 남은 것보다 많이 빼면 409, 그대로')
sql("UPDATE posts SET replace_count = 2 WHERE id = '%s'" % post_id)  # 남은 1회
st, body = save([{'photoId': pid(2)}])
check('2장 빼기 → 409 POST_REPLACE_LIMIT',
      st == 409 and (body or {}).get('code') == 'POST_REPLACE_LIMIT', (st, body))
check('그대로 3장', len(me()['photos']) == 3)
st, _ = save([{'photoId': pid(0)}, {'photoId': pid(2)}])
check('1장 빼기(남은 1회) → 200', st == 200, st)
check('남은 0회', me()['replaceRemaining'] == 0)

print('\n[무료도 9장] 등록 한도는 같고, 남에게 보이는 건 앞 두 칸')
sql("UPDATE posts SET replace_count = 0 WHERE id = '%s'" % post_id)
album_pass(owner, False)
b = me()
check('maxPhotos 9 · publicPhotos 2', (b['maxPhotos'], b.get('publicPhotos')) == (9, 2),
      (b['maxPhotos'], b.get('publicPhotos')))
st, _ = save([{'photoId': pid(0)}, {'photoId': pid(2)}] + [{'storageKey': new_key()} for _ in range(7)])
check('무료로 9장 → 200', st == 200, st)
b = me()
check('3번 칸부터 잠김', [p['locked'] for p in b['photos']] == [False, False] + [True] * 7,
      [p['locked'] for p in b['photos']])
ids = [p['id'] for p in b['photos']]
third = ids[2]
st, body = save([{'photoId': i} for i in ids] + [{'storageKey': new_key()}])
check('10장 → 409 POST_PHOTO_LIMIT(field 9)',
      st == 409 and (body or {}).get('code') == 'POST_PHOTO_LIMIT' and body.get('field') == '9', (st, body))
st, body = call('POST', '/posts/photos', to, {'storageKey': new_key()})
check('[촬영] 10번째 → 409 POST_PHOTO_LIMIT(field 9)',
      st == 409 and (body or {}).get('code') == 'POST_PHOTO_LIMIT' and body.get('field') == '9', (st, body))
st, _ = save([{'photoId': third}] + [{'photoId': i} for i in ids if i != third])
check('잠긴 사진을 맨 앞으로(9장 그대로) → 200', st == 200, st)
check('횟수 안 씀', me()['replaceRemaining'] == 3)

print('\n[남에게] 무료 = 슬롯 앞 두 장, 메인이 첫 장')
st, body = call('GET', '/users/%s/post-info' % owner, tv)
check('post-info 200', st == 200, (st, body))
import urllib.parse  # noqa: E402
keys = [urllib.parse.unquote(u.split('key=')[-1]) for u in body['photoUrls']]
first_key = scalar("SELECT storage_key FROM post_photos WHERE id = '%s'" % third)
second_key = 'verify/%s.jpg' % pid(0)
check('2장 · [옛 잠긴 사진, 0번]', keys == [first_key, second_key], (keys, first_key, second_key))

# ── 정리 ──
reset()
clear_ties([owner, viewer, other])
sql("DELETE FROM user_entitlements WHERE user_id IN ('%s','%s') AND kind = 'ALBUM_PASS'" % (owner, viewer))
check.finish()
