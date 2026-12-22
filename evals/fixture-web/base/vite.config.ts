import { defineConfig } from 'vite'
import { shopApi } from './server/shop-api'

export default defineConfig({
  plugins: [shopApi()],
})
