// 한국 시간 기준 오늘 날짜 'YYYY-MM-DD' (마감일 비교용)
// 배포 서버는 보통 UTC 시간대라서, 시간대를 지정하지 않으면 오전 9시 전에는 하루 전 날짜가 된다
export function today() {
  return new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Seoul' });
}
