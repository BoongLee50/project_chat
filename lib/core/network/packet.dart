import 'dart:convert';

/// 소켓 공통 봉투 `{op, seq, ts, data}` (docs/01 §2.1).
class Packet {
  const Packet({required this.op, this.seq, this.ts, this.data = const {}});

  final String op;

  /// 클라 시퀀스 — 전송 ACK 매칭/중복 방지에 사용.
  final int? seq;

  final int? ts;
  final Map<String, dynamic> data;

  String encode() => jsonEncode({
    'op': op,
    if (seq != null) 'seq': seq,
    'ts': ts ?? DateTime.now().millisecondsSinceEpoch,
    'data': data,
  });

  factory Packet.decode(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Packet(
      op: json['op'] as String? ?? '',
      seq: json['seq'] as int?,
      ts: json['ts'] as int?,
      data: json['data'] == null
          ? const {}
          : Map<String, dynamic>.from(json['data'] as Map),
    );
  }
}

/// 소켓 opcode (docs/01 §2.2). 서버 Opcodes.java와 1:1 대응.
abstract final class Op {
  // C → S
  static const auth = 'AUTH';
  static const ping = 'PING';
  static const roomSubscribe = 'ROOM_SUBSCRIBE';
  static const chatSend = 'CHAT_SEND';
  static const chatRead = 'CHAT_READ';

  /// 앱이 화면에 떠 있는가 `{active}` — 내려가 있으면 서버가 대화 요청을 푸시로 보낸다(기획서 261215 4-3).
  static const appState = 'APP_STATE';

  // S → C
  static const authOk = 'AUTH_OK';
  static const authFail = 'AUTH_FAIL';

  /// 같은 계정이 다른 기기에서 로그인 — 뒤이어 서버가 close 4001(docs/01 §2, 2026-12-12).
  static const sessionReplaced = 'SESSION_REPLACED';
  static const pong = 'PONG';
  static const chatSentAck = 'CHAT_SENT_ACK';
  static const chatRecv = 'CHAT_RECV';
  static const chatReadReceipt = 'CHAT_READ_RECEIPT';
  static const chatReqIncoming = 'CHAT_REQ_INCOMING';
  static const friendReqIncoming = 'FRIEND_REQ_INCOMING';
  static const friendState = 'FRIEND_STATE';
  static const roomState = 'ROOM_STATE';
  static const presenceUpdate = 'PRESENCE_UPDATE';
  static const unreadCount = 'UNREAD_COUNT';
  static const error = 'ERROR';
}
