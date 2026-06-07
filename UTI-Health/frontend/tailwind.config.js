/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        ink: '#17212b',
        clinic: '#0b7b7b',
        mint: '#d8f3e6',
        pulse: '#d95f59',
        marigold: '#f0b44c'
      },
      boxShadow: {
        panel: '0 18px 50px rgba(23, 33, 43, 0.10)'
      }
    }
  },
  plugins: []
};
