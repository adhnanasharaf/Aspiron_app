import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');
  const SUPABASE_URL = env.VITE_SUPABASE_URL || 'https://qtymztdqupkcwjdeiivz.supabase.co';
  const SUPABASE_KEY = env.VITE_SUPABASE_KEY || '';

  return {
    plugins: [react()],
    server: {
      port: 3000,
      open: false,
      proxy: {
        '/supabase': {
          target: SUPABASE_URL,
          changeOrigin: true,
          secure: false,
          rewrite: (path) => path.replace(/^\/supabase/, ''),
          headers: {
            'User-Agent': 'Aspiron-Admin-Server/1.0',
            ...(SUPABASE_KEY
              ? {
                  apikey: SUPABASE_KEY,
                  Authorization: `Bearer ${SUPABASE_KEY}`,
                }
              : {}),
          },
          configure: (proxy) => {
            proxy.on('proxyReq', (proxyReq) => {
              proxyReq.setHeader('User-Agent', 'Aspiron-Admin-Server/1.0');
              if (SUPABASE_KEY) {
                proxyReq.setHeader('apikey', SUPABASE_KEY);
                proxyReq.setHeader('Authorization', `Bearer ${SUPABASE_KEY}`);
              }
              proxyReq.removeHeader('sec-ch-ua');
              proxyReq.removeHeader('sec-ch-ua-mobile');
              proxyReq.removeHeader('sec-ch-ua-platform');
              proxyReq.removeHeader('sec-fetch-site');
              proxyReq.removeHeader('sec-fetch-mode');
              proxyReq.removeHeader('sec-fetch-dest');
            });
          },
        },
      },
    },
  };
});
