import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    // 같은 와이파이의 휴대폰에서 PC 주소(예: http://192.168.0.10:5173)로 접속할 수 있게 한다
    host: true,
    // 화면은 /api 로 요청하고, 개발 서버가 이를 백엔드(3000번)로 전달한다
    // → 휴대폰에서도 서버 주소를 따로 바꿀 필요가 없다
    proxy: {
      '/api': 'http://localhost:3000',
    },
  },
})
