// 動かし方
//   cd frontend
//   npm install
//   npm run dev
// Railsを3000番で起動しておくと http://localhost:5173 から登録・ログインできる

import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    // /users で始まるリクエストはRails(3000番)に送る
    // こうするとブラウザから見ると同じサーバーなのでCORSの設定がいらない(らしい)
    proxy: {
      '/users': 'http://localhost:3000',
    },
  },
})
