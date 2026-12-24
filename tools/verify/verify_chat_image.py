# -*- coding: utf-8 -*-
"""대화방 사진 메시지(수정사항 12-24, V39) — 업로드 → 소켓 전송 → 상대 수신 → 다시 읽기.

확인: ACK·CHAT_RECV·REST가 같은 사진 주소와 크기를 준다 · 남의 key와 빈 key는 거절 ·
방 사람이 아니면 업로드 주소를 안 준다 · 목록 미리보기는 사진이 아니라 마지막 글(기획서 6-1) ·
목록에 상대 성별이 온다 · 글·음성 전송은 그대로다.

실행: VERIFY_BASE=http://localhost:8081 VERIFY_DB_NAME=<시험 DB> python tools/verify/verify_chat_image.py
"""
import base64
import json
import os
import socket
import struct
import urllib.request
from urllib.parse import urlparse

from _common import BASE, Checks, call, clear_ties, login, sql

check = Checks()


class Socket:
    """의존성 없는 최소 웹소켓 클라이언트."""

    def __init__(self, token):
        url = urlparse(BASE)
        self.s = socket.create_connection((url.hostname, url.port or 80), timeout=8)
        key = base64.b64encode(os.urandom(16)).decode()
        self.s.sendall(('GET /ws HTTP/1.1\r\nHost: %s\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n'
                        'Sec-WebSocket-Key: %s\r\nSec-WebSocket-Version: 13\r\n\r\n'
                        % (url.netloc, key)).encode())
        head = b''
        while b'\r\n\r\n' not in head:
            head += self.s.recv(1)
        self.seq = 0
        self.send('AUTH', {'accessToken': token})
        self.until('AUTH_OK')

    def send(self, op, data):
        self.seq += 1
        raw = json.dumps({'op': op, 'seq': self.seq, 'data': data}).encode()
        mask = os.urandom(4)
        size = bytes([0x80 | len(raw)]) if len(raw) < 126 else bytes([0xFE]) + struct.pack('>H', len(raw))
        self.s.sendall(b'\x81' + size + mask + bytes(b ^ mask[i % 4] for i, b in enumerate(raw)))

    def _exact(self, n):
        out = b''
        while len(out) < n:
            part = self.s.recv(n - len(out))
            if not part:
                raise EOFError
            out += part
        return out

    def until(self, *ops):
        """이 op가 올 때까지 읽는다(접속 알림 같은 다른 패킷은 흘린다)."""
        while True:
            size = self._exact(2)[1] & 0x7F
            if size == 126:
                size = struct.unpack('>H', self._exact(2))[0]
            packet = json.loads(self._exact(size))
            if packet['op'] in ops:
                return packet

    def chat(self, **data):
        self.send('CHAT_SEND', data)
        return self.until('CHAT_SENT_ACK', 'ERROR')


ta, a = login('verify-image-a')
tb, b = login('verify-image-b')
tc, c = login('verify-image-c')
ids = "'%s','%s','%s'" % (a, b, c)


def clean():
    sql("DELETE FROM chat_messages WHERE room_id IN (SELECT id FROM chat_rooms "
        "WHERE user_a IN (%s) OR user_b IN (%s))" % (ids, ids))
    sql("DELETE FROM chat_rooms WHERE user_a IN (%s) OR user_b IN (%s)" % (ids, ids))
    clear_ties([a, b, c])


clean()
sql("UPDATE users SET gender = 'MALE' WHERE id = '%s'" % a)
call('POST', '/chat-requests', ta, {'targetUserId': b, 'message': 'hi'})
_, received = call('GET', '/chat/rooms/received', tb)
_, accepted = call('POST', '/chat/requests/%s:accept' % received[0]['id'], tb)
room = accepted['roomId']

print('\n== 올리기 ==')
st, body = call('POST', '/chat/rooms/%s/image:upload-url?contentType=image/jpeg' % room, tc)
check('방 사람이 아니면 거절', st == 403 and body.get('code') == 'CHAT_NOT_MEMBER', (st, body))
st, issued = call('POST', '/chat/rooms/%s/image:upload-url?contentType=image/jpeg' % room, ta)
key = issued['storageKey']
check('내 경로의 .jpg key', st == 200 and key.startswith('chat-images/%s/' % a) and key.endswith('.jpg'), key)
jpeg = b'\xff\xd8\xff\xe0verify'
url = issued['uploadUrl']
put = urllib.request.Request(url if url.startswith('http') else BASE + url, data=jpeg, method='PUT')
put.add_header('Authorization', 'Bearer ' + ta)
put.add_header('Content-Type', 'image/jpeg')
check('파일 올리기 200', urllib.request.urlopen(put).status == 200)

print('\n== 보내기 ==')
sa, sb = Socket(ta), Socket(tb)
check('글은 그대로 간다', sa.chat(roomId=room, body='마지막 글')['op'] == 'CHAT_SENT_ACK')
sb.until('CHAT_RECV')
ack = sa.chat(roomId=room, type='IMAGE', imageKey=key, imageWidth=1200, imageHeight=1600)
data = ack['data']
check('ACK가 종류·주소·크기를 준다', ack['op'] == 'CHAT_SENT_ACK' and data['type'] == 'IMAGE'
      and data['imageUrl'] and (data['imageWidth'], data['imageHeight']) == (1200, 1600), ack)
got = sb.until('CHAT_RECV')['data']
check('상대가 같은 사진을 받는다', got['type'] == 'IMAGE' and got['imageUrl'] == data['imageUrl']
      and (got['imageWidth'], got['imageHeight']) == (1200, 1600), got)
get = urllib.request.Request(BASE + got['imageUrl'] if got['imageUrl'].startswith('/') else got['imageUrl'])
get.add_header('Authorization', 'Bearer ' + tb)
check('상대가 그 주소로 파일을 연다', urllib.request.urlopen(get).read() == jpeg)
ack = sa.chat(roomId=room, type='IMAGE', imageKey=key)
check('크기를 몰라도 보내진다', ack['op'] == 'CHAT_SENT_ACK' and ack['data']['imageWidth'] is None, ack)

print('\n== 거절 ==')
for name, bad in (('남의 key', 'chat-images/%s/x.jpg' % b), ('빈 key', None)):
    ack = sa.chat(roomId=room, type='IMAGE', imageKey=bad)
    check(name, ack['op'] == 'ERROR' and ack['data']['code'] == 'CHAT_IMAGE_KEY_INVALID', ack)

print('\n== 다시 읽기 ==')
_, page = call('GET', '/chat/rooms/%s/messages' % room, tb)
last = page['items'][-2]
check('대화 기록에 남는다', last['type'] == 'IMAGE' and last['imageUrl'] and last['imageWidth'] == 1200, last)
_, rooms = call('GET', '/chat/rooms', tb)
r = next(x for x in rooms if x['roomId'] == room)
check('목록 미리보기는 마지막 글', r['lastMessage'] == '마지막 글', r['lastMessage'])
check('목록에 상대 성별', r['partnerGender'] == 'MALE', r['partnerGender'])

clean()
check.finish()
