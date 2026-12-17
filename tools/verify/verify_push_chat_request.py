# -*- coding: utf-8 -*-
"""대화 요청 푸시(기획서 261215 4-3) — 앱이 떠 있으면 소켓만, 내려가 있거나 꺼져 있으면 푸시.

진짜 구글 대신 **이 스크립트가 가짜 FCM(127.0.0.1:9099)** 이 된다. 서버를 이렇게 띄워야 한다(8081 · 시험용 DB 권장):
  --app.push.fcm.credentials-file=<가짜 키 json: token_uri=http://127.0.0.1:9099/token>
  --app.push.fcm.base-url=http://127.0.0.1:9099
실행: VERIFY_BASE=http://localhost:8081 VERIFY_DB_NAME=<시험 DB> python tools/verify/verify_push_chat_request.py
"""
import base64
import json
import os
import socket
import struct
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse

from _common import BASE, Checks, call, login, scalar, sql

sent = []
check = Checks()


class FakeFcm(BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers.get('Content-Length') or 0))
        code, reply = 200, {'access_token': 'AT', 'expires_in': 3600, 'name': 'x'}
        if self.path != '/token':
            message = json.loads(body)['message']
            sent.append(message)
            if message['token'].startswith('dead'):
                code, reply = 404, {'error': {'status': 'NOT_FOUND',
                                              'details': [{'errorCode': 'UNREGISTERED'}]}}
        raw = json.dumps(reply).encode()
        self.send_response(code)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def log_message(self, *args):
        pass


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
        self.send('AUTH', {'accessToken': token})
        assert self.recv()['op'] == 'AUTH_OK'

    def send(self, op, data):
        raw, mask = json.dumps({'op': op, 'data': data}).encode(), os.urandom(4)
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

    def recv(self):
        size = self._exact(2)[1] & 0x7F
        if size == 126:
            size = struct.unpack('>H', self._exact(2))[0]
        return json.loads(self._exact(size))

    def close(self):
        self.s.close()


threading.Thread(target=HTTPServer(('127.0.0.1', 9099), FakeFcm).serve_forever, daemon=True).start()

n = [0]


def ask(to_uid):
    """새 사람이 대화를 신청한다 → (그때 나간 푸시 목록, 신청 id)."""
    n[0] += 1
    token, uid = login('verify-push-from-%d-%d' % (os.getpid(), n[0]))
    sql("UPDATE users SET nickname=NULL WHERE nickname='푸시%d'" % n[0])  # 지난번에 돌린 것
    sql("UPDATE users SET nickname='푸시%d' WHERE id='%s'" % (n[0], uid))
    before = len(sent)
    status, body = call('POST', '/chat-requests', token, {'targetUserId': to_uid, 'message': '안녕하세요'})
    assert status in (200, 201, 204), (status, body)
    time.sleep(1.5)
    return sent[before:], scalar("SELECT id FROM chat_requests WHERE from_user='%s'" % uid)


tag = 'verify-push-to-%d' % os.getpid()
token, me = login(tag)
fcm = 'tok-%d' % os.getpid()
reg = {'token': fcm, 'platform': 'ANDROID', 'lang': 'ko'}
check('토큰 없으면 푸시 없음', ask(me)[0] == [])
check('토큰 등록', call('PUT', '/me/push-token', token, reg)[0] == 200)
check('언어가 이상하면 400', call('PUT', '/me/push-token', token, {**reg, 'lang': 'en'})[0] == 400)

got, rid = ask(me)
check('앱이 꺼져 있으면 푸시 1번', len(got) == 1, got)
check('문구 = 기획서', got and got[0]['notification']['body'] == '푸시%d님이 이야기를 나누고 싶어해요' % n[0], got)
check('누르면 열 신청 id', got and got[0]['data'] == {'type': 'CHAT_REQUEST', 'requestId': rid}, got)

ws = Socket(token)
check('앱이 떠 있으면 푸시 없음', ask(me)[0] == [])
check('대신 소켓으로 온다', ws.recv()['op'] == 'CHAT_REQ_INCOMING')
ws.send('APP_STATE', {'active': False})
time.sleep(0.3)
check('앱을 내리면 푸시', len(ask(me)[0]) == 1)
ws.send('APP_STATE', {'active': True})
time.sleep(0.3)
check('다시 올리면 푸시 없음', ask(me)[0] == [])
ws.close()

call('PUT', '/me/push-token', token, {**reg, 'lang': 'ja'})
check('일본어 기기는 일본어', ask(me)[0][0]['notification']['body'].startswith('푸시%dさん' % n[0]))

other, other_id = login(tag + '-b')
call('PUT', '/me/push-token', other, reg)
check('같은 폰에서 계정을 바꾸면 옛 계정엔 안 간다', ask(me)[0] == [])
check('새 계정에 간다', len(ask(other_id)[0]) == 1)

login(tag + '-b')
check('다른 기기 로그인 → 옛 기기엔 안 간다', ask(other_id)[0] == [])

token, _ = login(tag)
call('PUT', '/me/push-token', token, {**reg, 'token': 'dead-%d' % os.getpid()})
check('앱이 지워진 기기', len(ask(me)[0]) == 1)
check('죽은 토큰은 지워진다', scalar("SELECT COUNT(*) FROM push_tokens WHERE user_id='%s'" % me) == '0')
call('PUT', '/me/push-token', token, reg)
call('DELETE', '/me/push-token', token)
check('해제하면 푸시 없음', ask(me)[0] == [])
check.finish()
