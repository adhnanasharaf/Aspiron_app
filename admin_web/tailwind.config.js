/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        background: '#0A0F1D',
        surface: '#111827',
        surfaceBorder: '#1F2937',
        primary: '#0D9488',
        primaryLight: '#14B8A6',
        primaryDark: '#0F766E',
        emeraldAccent: '#10B981',
        gold: '#F59E0B',
      }
    },
  },
  plugins: [],
}
