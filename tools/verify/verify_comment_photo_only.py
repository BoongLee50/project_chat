# -*- coding: utf-8 -*-
"""댓글은 글이나 사진 중 하나만 있으면 된다 — 수정사항 2026-12-24. 포스트와 한마디가 같은 서버 코드를 쓴다.

규칙
  1. 사진만 있는 댓글·답글은 저장된다(`body`가 없거나, 비었거나, 공백뿐이어도) — 글은 빈 글자
  2. 글도 사진도 없으면 400 `VALIDATION_FAILED`
  3. 남의 사진 key는 여전히 거절 · 50자 제한도 그대로
  4. 목록에 작성자 성별(`authorGender`)이 온다 — 얼굴 사진이 없을 때 그릴 그림

실행: python tools/verify/verify_comment_photo_only.py   (local 프로필 서버 + MariaDB)
"""
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])
from _common import Checks, call, clear_ties, login, publish_post, sql  # noqa: E402

check = Checks()

to, owner = login('verify-cphoto-owner')
tv, other = login('verify-cphoto-other')
clear_ties([owner, other])
for tok, nick, gender in ((to, 'vcphO', 'FEMALE'), (tv, 'vcphV', 'MALE')):
    call('POST', '/profile', tok,
         {'nickname': nick, 'birthYear': 2000, 'gender': gender, 'country': 'KR'})

post_id = 'vcph-' + owner[:8]
sql("DELETE FROM comments WHERE target_type = 'POST' AND target_id = '%s'" % post_id)
publish_post(owner, post_id)
url = '/posts/%s/comments' % owner
key = 'comment-images/%s/verify.jpg'


def rows():
    return call('GET', url, tv)[1]


print('\n[사진만]')
for name, body in (('body 없음', {}), ('body 빈 글자', {'body': ''}), ('body 공백', {'body': '   '})):
    st, got = call('POST', url, tv, dict(body, imageKey=key % other))
    check('%s + 사진 → 200' % name, st == 200, (st, got))
got = rows()
check('셋 다 글은 빈 글자, 사진은 있다',
      len(got) == 3 and all(c['body'] == '' and c['imageUrl'] for c in got), got)
check('작성자 성별이 온다', all(c.get('authorGender') == 'MALE' for c in got), got)
st, body = call('POST', url, to, {'imageKey': key % owner, 'parentId': got[0]['id']})
check('사진만 있는 답글 → 200', st == 200, (st, body))

print('\n[거절]')
for name, body in (('아무것도 없음', {}), ('공백뿐', {'body': '  '}), ('빈 key', {'body': '', 'imageKey': ''})):
    st, got = call('POST', url, tv, body)
    check('%s → 400 VALIDATION_FAILED' % name,
          st == 400 and (got or {}).get('code') == 'VALIDATION_FAILED', (st, got))
st, got = call('POST', url, tv, {'imageKey': key % owner})
check('남의 사진 key → 403', st == 403 and got.get('code') == 'COMMENT_IMAGE_KEY_INVALID', (st, got))
st, got = call('POST', url, tv, {'body': '가' * 51, 'imageKey': key % other})
check('사진이 있어도 51자는 거절', st == 400 and got.get('code') == 'COMMENT_TOO_LONG', (st, got))

print('\n[글만]')
st, got = call('POST', url, tv, {'body': '예뻐요'})
check('글만 → 200(그대로)', st == 200 and any(c['body'] == '예뻐요' for c in rows()), (st, got))

sql("DELETE FROM comments WHERE target_type = 'POST' AND target_id = '%s'" % post_id)
sql("DELETE FROM post_photos WHERE post_id = '%s'" % post_id)
sql("DELETE FROM posts WHERE id = '%s'" % post_id)
check.finish()
