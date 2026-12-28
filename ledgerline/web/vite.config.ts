import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: { proxy: { '/api': 'http://localhost:5081' } },   // while developing
  build: { outDir: '../api/wwwroot', emptyOutDir: true },   // for production, the API serves these files
})
