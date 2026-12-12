package com.moonlighttalk.server.scheduler;

import com.moonlighttalk.server.garden.service.FeedSessionStore;
import com.moonlighttalk.server.scheduler.service.SchedulerService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 배치 트리거. 시각은 KST 고정이며 <b>영업일 경계({@code app.session.rollover-hour})와 맞춰야 한다</b>
 * (경계 판정은 {@code SessionTimeService}, 배치 시각은 cron이라 두 곳에 있다).
 *
 * <p>범위: 지난 영업일 정리 + 메시지 보관 만료 + BM 만료 정리(+ 프레즌스 청소는 별도).
 *
 * <p>Plan_3에서 게이트가 폐지되며 17시 개방·06시 매칭방 일괄 종료 잡이 사라졌고,
 * 한동안 <b>대화방이 저절로 닫히지 않았다.</b> 2026-09-06 기획 답변으로 규칙이 정해졌다 —
 * <b>방 안에 채팅 로그가 하나도 남지 않으면 그 방은 사라진다</b>({@link SchedulerService#closeEmptyRooms()}).
 * 메시지가 30일 뒤 사라지므로 결국 "30일간 무대화면 종료"가 된다.
 */
@Component
public class ScheduledJobs {

    private static final Logger log = LoggerFactory.getLogger(ScheduledJobs.class);
    private static final String KST = "Asia/Seoul";

    private final SchedulerService schedulerService;
    private final FeedSessionStore feedSessions;

    public ScheduledJobs(SchedulerService schedulerService, FeedSessionStore feedSessions) {
        this.schedulerService = schedulerService;
        this.feedSessions = feedSessions;
    }

    /**
     * 지난 영업일 정리. 경계 정각(00초)에 돌리면 {@code currentSessionDate()}가 막 넘어가는 순간과
     * 부딪히므로 <b>1초 뒤</b>에 돈다(2026-12-12 사용자 "매 18시 정각" — 예전엔 18:05).
     * 세 잡이 같은 시각이지만 스케줄러 스레드가 하나라 차례로 돈다.
     */
    @Scheduled(cron = "${app.scheduler.daily-cleanup-cron:1 0 18 * * *}", zone = KST)
    public void dailyCleanup() {
        schedulerService.cleanupPreviousSessions();
    }

    /**
     * 보관 만료 메시지 삭제(FIFO) → 그 결과 <b>비어 버린 대화방 종료</b>.
     * (예전엔 정리 배치와 겹치지 않게 18:20으로 뺐다 — 지금은 같은 18:00:01, 스레드 하나라 차례로 돈다.)
     *
     * <p>⚠️ <b>순서가 있다.</b> 메시지를 먼저 지워야 방이 "비었는지" 판정할 수 있다.
     * 두 개를 따로 걸면 사이에 다른 잡이 끼어들 수 있어 한 메서드로 묶었다.
     */
    @Scheduled(cron = "${app.scheduler.message-retention-cron:1 0 18 * * *}", zone = KST)
    public void purgeExpiredMessages() {
        schedulerService.purgeExpiredMessages();
        schedulerService.closeEmptyRooms();
    }

    /**
     * <b>답하지 않은 신청 만료</b>(대화·친구) — 기획 6-2 "14일동안 아무런 회신을 하지 않을 경우".
     *
     * <p>정리·메시지 보관 배치와 같은 18:00:01에 돈다. 셋을 한 메서드로 묶지 않은 건
     * 이 잡만 <b>순서에 얽매이지 않기</b> 때문이다 — 메시지·방과 달리 신청은 서로 의존하지 않는다.
     */
    @Scheduled(cron = "${app.scheduler.request-expiry-cron:1 0 18 * * *}", zone = KST)
    public void expireStaleRequests() {
        schedulerService.expireStaleRequests();
    }

    /**
     * BM 만료 정리(구독·엔티틀먼트·부스트). 부스트는 1시간짜리라 하루 한 번으로는 느려
     * 10분마다 돈다. 판정은 expires_at으로 하므로 늦어도 권한이 새지는 않는다.
     */
    @Scheduled(fixedDelayString = "${app.scheduler.benefit-expiry-ms:600000}")
    public void expireBenefits() {
        schedulerService.expireBenefits();
    }

    /**
     * 만료된 피드 순서를 메모리에서 치운다(③단계).
     *
     * <p>조회할 때도 TTL을 보므로 이게 없어도 잘못된 순서가 나가지는 않는다. 다만
     * <b>다시 들어오지 않는 사용자의 순서가 계속 남는다</b> — 그것만 정리하는 잡이다.
     */
    @Scheduled(fixedDelayString = "${app.scheduler.feed-session-evict-ms:600000}")
    public void evictFeedSessions() {
        int evicted = feedSessions.evictExpired();
        if (evicted > 0) {
            log.debug("[배치] 만료된 피드 순서 {}건 정리", evicted);
        }
    }
}
