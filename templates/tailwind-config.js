/** @type {import('tailwindcss').Config} */
module.exports = {
  darkMode: 'class', // 'class' atau 'selector'
  content: [
    './resources/views/**/*.blade.php',
    './resources/js/**/*.jsx',
    './resources/js/**/*.vue',
  ],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#eff6ff',
          100: '#e0f2fe',
          200: '#bae6fd',
          300: '#7fcdfd',
          400: '#22c55e',
          500: '#0891b2',
          600: '#0e4f83',
          700: '#0e4f83',
          800: '#0f172a',
          900: '#0f172a',
        },
        secondary: {
          50: '#f8fafc',
          600: '#475569',
          700: '#1e293b',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        display: ['Geist', 'sans-serif'],
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
    require('@tailwindcss/line-clamp'),
  ],
}