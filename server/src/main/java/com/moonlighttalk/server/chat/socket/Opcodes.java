package com.moonlighttalk.server.chat.socket;

/** 소켓 opcode (01 문서 §2.2). */
public final class Opcodes {

    private Opcodes() {
    }

    // C → S
    public static final String AUTH = "AUTH";
    public static final String PING = "PING";
    public static final String ROOM_SUBSCRIBE = "ROOM_SUBSCRIBE";
    public static final String CHAT_SEND = "CHAT_SEND";
    public static final String CHAT_READ = "CHAT_READ";
    /** 앱이 화면에 떠 있는가 {@code {active}} — 내려가 있으면 대화 요청을 푸시로 보낸다(기획서 261215 4-3). */
    public static final String APP_STATE = "APP_STATE";

    // S → C
    public static final String AUTH_OK = "AUTH_OK";
    public static final String AUTH_FAIL = "AUTH_FAIL";
    public static final String PONG = "PONG";
    public static final String CHAT_SENT_ACK = "CHAT_SENT_ACK";
    public static final String CHAT_RECV = "CHAT_RECV";
    public static final String CHAT_READ_RECEIPT = "CHAT_READ_RECEIPT";
    public static final String CHAT_REQ_INCOMING = "CHAT_REQ_INCOMING";
    public static final String FRIEND_REQ_INCOMING = "FRIEND_REQ_INCOMING";
    public static final String FRIEND_STATE = "FRIEND_STATE";
    public static final String ROOM_STATE = "ROOM_STATE";
    public static final String PRESENCE_UPDATE = "PRESENCE_UPDATE";
    public static final String UNREAD_COUNT = "UNREAD_COUNT";
    public static final String ERROR = "ERROR";
    /** 다른 기기에서 같은 계정으로 로그인했다 — 이 패킷을 보낸 뒤 서버가 연결을 닫는다(close 4001). */
    public static final String SESSION_REPLACED = "SESSION_REPLACED";
}
