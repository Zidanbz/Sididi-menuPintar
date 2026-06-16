import type { Config } from 'tailwindcss';

const config: Config = {
  content: [
    './app/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        ink: '#173B34',
        muted: '#65746E',
        health: '#1B8A6B',
        coral: '#EB7A59',
        skydeep: '#4B6FB5',
      },
      boxShadow: {
        panel: '0 18px 48px rgba(23, 59, 52, 0.08)',
      },
    },
  },
  plugins: [],
};

export default config;
