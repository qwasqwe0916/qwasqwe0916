export const STATUS_LABELS = { OPEN: '모집중', CLOSED: '모집완료' };

export function formatDate(value) {
  return new Date(value).toLocaleDateString('ko-KR');
}

// 'YYYY-MM-DD' → '2026. 11. 30.' (시간대 변환 없이)
export function formatDeadline(deadline) {
  if (!deadline) return '상시 모집';
  const [y, m, d] = deadline.split('-').map(Number);
  return new Date(y, m - 1, d).toLocaleDateString('ko-KR');
}

export const APPLICATION_STATUS_LABELS = { PENDING: '대기', ACCEPTED: '수락', REJECTED: '거절' };

// 오늘 날짜 'YYYY-MM-DD' (사용자 기기 시간 기준, 날짜 입력칸의 min 값용)
export function todayString() {
  const now = new Date();
  const pad = (n) => String(n).padStart(2, '0');
  return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`;
}
