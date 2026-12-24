# -*- coding: utf-8 -*-
"""달빛 한마디 검증 (기획서 261011 9-1·9-2, V29).

확인하는 것:
  1. **내 답을 등록해야 남의 답을 본다**(9-1) — 등록 전 [답글 목록]·남의 [답글 상세]는
     403 `DAILY_ANSWER_NOT_YET`. 내 것은 등록 직후 볼 수 있다.
  2. 답변글 **200자**(띄어쓰기 포함) — **코드포인트**로 센다. 이모지가 섞인 200자는 되고
     (`length()`로 세면 201이라 예전엔 거절됐다 — 함정 #82), 201자는 `DAILY_ANSWER_TOO_LONG`.
  3. 목록 셀 재료 — 얼굴 사진(`photoUrl`) · 접속(`online`) · 나라 · 시간(`createdAt`)이 실린다.
  5. **글이나 사진 중 하나만 있으면 등록된다**(수정사항 2026-12-24) · 목록에 성별(`gender`)이 온다.
  4. **내 한마디에는 좋아요도, 먼저 댓글도 못 한다**(2026-10-11 사용자 결정). 남의 댓글에 답글은 된다.

실행: python tools/verify/verify_word.py   (local 프로필 서버 + MariaDB)
⚠️ 두 검증 계정의 답을 지우고 시작하고, 끝나면 다시 지운다(하루 한 번만 쓸 수 있고, 실기기 목록에도 뜬다).
"""
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])

from _common import Checks, call, clear_ties, login, sql  # noqa: E402

check = Checks()

print('== 계정 준비 ==')
ta, a = login('verify-word-a')
tb, b = login('verify-word-b')
clear_ties([a, b])
call('POST', '/profile', ta,
     {'nickname': 'vwordA', 'birthYear': 2000, 'gender': 'FEMALE', 'country': 'KR'})
call('POST', '/profile', tb,
     {'nickname': 'vwordB', 'birthYear': 2001, 'gender': 'MALE', 'country': 'JP'})
st, today = call('GET', '/daily-question/today?lang=ko', ta)
check('오늘의 질문', st == 200 and today.get('question'), st)
sql("DELETE FROM daily_answers WHERE user_id IN ('%s','%s')" % (a, b))
print('  A=%s(KR)  B=%s(JP)' % (a, b))

print('\n== 1. 등록 전에는 목록이 닫혀 있다 ==')
st, body = call('GET', '/daily-question/answers', ta)
check('등록 전 목록 → 403 DAILY_ANSWER_NOT_YET',
      st == 403 and body.get('code') == 'DAILY_ANSWER_NOT_YET', (st, body))

print('\n== 2. 200자 — 코드포인트 ==')
too_long = 'a' * 200 + '😀'
st, body = call('POST', '/daily-question/answers', ta, {'body': too_long})
check('201자(이모지 포함) → 400 DAILY_ANSWER_TOO_LONG',
      st == 400 and body.get('code') == 'DAILY_ANSWER_TOO_LONG', (st, body))

just = '오늘 ' + '가' * 196 + '😀'  # 코드포인트 200, UTF-16 201
assert len(just.encode('utf-16-le')) // 2 == 201
st, mine = call('POST', '/daily-question/answers', ta, {'body': just})
check('이모지 섞인 200자 → 등록된다', st == 200 and mine.get('body') == just, st)
check('DB에도 200자 그대로', sql(
    "SELECT CHAR_LENGTH(body) FROM daily_answers WHERE user_id = '%s'" % a) == [['200']])

st, body = call('POST', '/daily-question/answers', ta, {'body': '두 번째'})
check('하루 한 번 → 409 DAILY_ANSWER_ALREADY',
      st == 409 and body.get('code') == 'DAILY_ANSWER_ALREADY', (st, body))

print('\n== 1-2. 남의 상세도 등록 뒤에만 ==')
st, body = call('GET', '/daily-question/answers/%s' % mine['id'], tb)
check('B(미등록)가 A의 상세 → 403', st == 403 and body.get('code') == 'DAILY_ANSWER_NOT_YET',
      (st, body))
st, body = call('GET', '/daily-question/answers', tb)
check('B(미등록) 목록 → 403', st == 403, st)
st, _ = call('GET', '/daily-question/answers/me', ta)
check('A는 내 한마디를 본다', st == 200, st)

st, b_mine = call('POST', '/daily-question/answers', tb, {'body': 'こんばんは'})
check('B 등록', st == 200, st)
st, rows = call('GET', '/daily-question/answers', tb)
check('B 등록 뒤 목록이 열린다', st == 200 and isinstance(rows, list), st)
st, body = call('GET', '/daily-question/answers/%s' % mine['id'], tb)
check('B 등록 뒤 A의 상세가 열린다', st == 200, st)

print('\n== 3. 셀 재료 ==')
row = next((r for r in rows if r['id'] == mine['id']), None)
check('목록에 A가 있다', row is not None)
if row:
    for key in ('photoUrl', 'online', 'country', 'createdAt'):
        check('셀 재료 `%s`가 실린다' % key, key in row, row.get(key))
    check('A의 나라는 KR', row.get('country') == 'KR')

print('\n== 4. 내 한마디에는 좋아요·먼저 댓글 금지 (2026-10-11 사용자 결정) ==')
st, body = call('POST', '/daily-question/answers/%s/like' % mine['id'], ta)
check('A가 자기 한마디에 좋아요 → 403 DAILY_ANSWER_SELF_LIKE',
      st == 403 and body.get('code') == 'DAILY_ANSWER_SELF_LIKE', (st, body))
st, _ = call('POST', '/daily-question/answers/%s/like' % mine['id'], tb)
check('B가 A의 한마디에 좋아요 → 된다', st == 200, st)
st, body = call('POST', '/daily-question/answers/%s/comments' % mine['id'], ta, {'body': '내가 먼저'})
check('A가 자기 한마디에 1단계 댓글 → 403 DAILY_ANSWER_SELF_COMMENT',
      st == 403 and body.get('code') == 'DAILY_ANSWER_SELF_COMMENT', (st, body))
st, _ = call('POST', '/daily-question/answers/%s/comments' % mine['id'], tb, {'body': 'すてき'})
check('B가 A의 한마디에 댓글 → 된다', st == 200, st)
st, cs = call('GET', '/daily-question/answers/%s/comments' % mine['id'], ta)
parent = cs[0]['id'] if st == 200 and cs else None
st, body = call('POST', '/daily-question/answers/%s/comments' % mine['id'], ta,
                {'body': '고마워요', 'parentId': parent})
check('A가 B의 댓글에 답글(A → B → A의 B 자리) → 된다', st == 200, (st, body))
sql("DELETE FROM comments WHERE target_type = 'DAILY_ANSWER' AND target_id IN ('%s','%s')"
    % (mine['id'], b_mine['id']))

print('\n== 5. 글이나 사진 중 하나만 있으면 된다 (수정사항 2026-12-24) ==')
sql("DELETE FROM daily_answers WHERE user_id = '%s'" % b)
for name, req in (('아무것도 없음', {}), ('공백뿐', {'body': '  '}), ('빈 key', {'body': '', 'imageKey': ''})):
    st, body = call('POST', '/daily-question/answers', tb, req)
    check('%s → 400 VALIDATION_FAILED' % name,
          st == 400 and body.get('code') == 'VALIDATION_FAILED', (st, body))
st, body = call('POST', '/daily-question/answers', tb, {'imageKey': 'daily-answers/%s/verify.jpg' % a})
check('남의 사진 key → 403', st == 403 and body.get('code') == 'DAILY_ANSWER_IMAGE_KEY_INVALID', (st, body))
for name, req in (('body 없음', {}), ('body 공백', {'body': '   '})):
    st, body = call('POST', '/daily-question/answers', tb,
                    dict(req, imageKey='daily-answers/%s/verify.jpg' % b))
    check('%s + 사진 → 등록, 글은 빈 글자' % name,
          st == 200 and body.get('body') == '' and body.get('imageUrl'), (st, body))
    if name == 'body 없음':
        sql("DELETE FROM daily_answers WHERE user_id = '%s'" % b)
st, rows = call('GET', '/daily-question/answers', ta)
genders = {r['userId']: r.get('gender') for r in rows}
check('목록에 성별이 온다(얼굴 사진이 없을 때 그림)',
      genders.get(a) == 'FEMALE' and genders.get(b) == 'MALE', genders)
st, body = call('GET', '/daily-question/answers/me', tb)
check('내 한마디에도 성별이 온다', st == 200 and body.get('gender') == 'MALE', (st, body))

# 검증 데이터는 실기기 목록에도 뜬다(함정 #81) — 끝나면 지운다. 화면을 보려면 이 줄을 잠시 막을 것.
sql("DELETE FROM daily_answers WHERE user_id IN ('%s','%s')" % (a, b))

check.finish()
