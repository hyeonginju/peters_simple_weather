import { initializeApp } from 'firebase-admin/app';

// 폴러 모듈이 getFirebaseApp()을 부르기 전에 기본 앱을 초기화한다(자격증명 자동 = ADC).
// Functions 런타임은 GOOGLE_APPLICATION_CREDENTIALS/메타데이터 서버로 인증되므로 인자 불필요.
initializeApp();

import { onSchedule, type ScheduleOptions } from 'firebase-functions/v2/scheduler';
import { defineSecret } from 'firebase-functions/params';
import { logger } from 'firebase-functions/v2';

import { pollAndPushAlerts } from '../../backend/src/alerts/poller';
import { pollAndAccumulatePrecip } from '../../backend/src/precip/poller';

// KMA 서비스 키는 Secret Manager로 주입한다(코드/환경변수에 평문 저장 안 함).
// backend/src/config.ts가 process.env.KMA_SERVICE_KEY를 lazy로 읽으므로, 폴 처리
// 중(런타임)에 이 시크릿이 env로 보이도록 secrets에 바인딩만 해주면 된다.
const KMA_SERVICE_KEY = defineSecret('KMA_SERVICE_KEY');

// 비용 메모 — 2세대 함수는 cpu를 지정하지 않으면 메모리와 무관하게 1 vCPU가 붙고,
// Cloud Run은 요청이 처리 중인 전체 시간(KMA 응답 대기·셀 간 sleep 포함)에 그 vCPU를
// 과금한다. 두 폴러는 거의 I/O 대기뿐이라 1 vCPU는 낭비이고, 실제로 2026-11에 무료
// 사용량을 넘겨 CPU 요금이 매일 청구됐다. 'gcf_gen1'(256MiB → 0.1666 vCPU)로 낮춰
// vCPU-초를 1/6로 줄이고, 강수 폴링은 1시간에 1번만 돌도록 분리해 무료 한도 안에 둔다.
// 예산 알림은 과금을 막지 못하므로 실제 하드 가드는 여기(cpu·maxInstances)서 건다.
const COMMON: Omit<ScheduleOptions, 'schedule'> = {
  timeZone: 'Asia/Seoul',
  region: 'asia-northeast3',
  secrets: [KMA_SERVICE_KEY],
  memory: '256MiB',
  cpu: 'gcf_gen1',
};

/**
 * 5분마다 특보를 확인해 새 발표가 있으면 FCM 푸시를 보낸다.
 * 예전엔 외부 크론(cron-job.org)이 Render의 /internal/poll-alerts를 두드렸지만, 이제
 * 스케줄러가 직접 호출한다 — Render를 24/7 warm으로 유지할 필요가 없다.
 */
export const pollAlerts = onSchedule(
  {
    ...COMMON,
    schedule: '*/5 * * * *',
    timeoutSeconds: 120,
    // cpu < 1이면 동시성 1. 이전 실행이 아직 돌고 있으면 이번 트리거는 버린다
    // (5분 뒤 다음 폴링이 같은 발표를 다시 본다 — 중복은 stateStore가 막는다).
    maxInstances: 1,
  },
  async () => {
    const results = await pollAndPushAlerts();
    const pushed = results.filter((r) => r.pushed).length;
    logger.info(`[pollAlerts] 특보 폴 완료 — ${pushed}건 푸시`, { results });
  },
);

/**
 * 매시 15분에 활성 셀의 직전 1시간 실측 강수량(RN1)을 Firestore에 누적한다.
 * 초단기실황은 매시 정각 발표·약 10분 뒤 조회 가능하므로 :15에 한 번이면 충분하다.
 * 예전처럼 5분 트리거에 얹으면 인스턴스 메모리의 lastPolledSlot 가드에만 기대게 되어,
 * 콜드 스타트나 두 번째 인스턴스에서 같은 시간대를 통째로 다시 돌았다.
 */
export const pollPrecip = onSchedule(
  {
    ...COMMON,
    schedule: '15 * * * *',
    // 셀 수 × (KMA 응답 + 400ms 간격)이라 셀이 많으면 5분을 넘길 수 있다. 다음
    // 트리거(1시간 뒤)보다 충분히 짧게만 잡는다.
    timeoutSeconds: 900,
    maxInstances: 1,
  },
  async () => {
    const result = await pollAndAccumulatePrecip();
    logger.info('[pollPrecip] 강수 폴 완료', result);
  },
);
