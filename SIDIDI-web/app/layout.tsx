import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'SIDIDI Dashboard',
  description: 'Dashboard penelitian monitoring hipertensi SIDIDI',
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="id">
      <body>{children}</body>
    </html>
  );
}
