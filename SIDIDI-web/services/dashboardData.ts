import type { Metric, RespondentActivity, TrendPoint } from '@/types/dashboard';

export const metrics: Metric[] = [
  {
    label: 'Total Responden',
    value: '128',
    description: 'Terdaftar dalam penelitian',
    tone: 'health',
  },
  {
    label: 'Responden Aktif',
    value: '104',
    description: 'Mencatat aktivitas 7 hari terakhir',
    tone: 'sky',
  },
  {
    label: 'Rata-rata Tekanan Darah',
    value: '131 / 84',
    description: 'mmHg dari input terakhir',
    tone: 'coral',
  },
  {
    label: 'Kepatuhan',
    value: '81%',
    description: 'Rata-rata kepatuhan pencatatan',
    tone: 'health',
  },
];

export const trendData: TrendPoint[] = [
  { date: 'Sen', systolic: 132, diastolic: 86, sodium: 1820 },
  { date: 'Sel', systolic: 130, diastolic: 85, sodium: 1710 },
  { date: 'Rab', systolic: 128, diastolic: 83, sodium: 1680 },
  { date: 'Kam', systolic: 131, diastolic: 84, sodium: 1760 },
  { date: 'Jum', systolic: 129, diastolic: 82, sodium: 1640 },
  { date: 'Sab', systolic: 127, diastolic: 81, sodium: 1580 },
  { date: 'Min', systolic: 130, diastolic: 83, sodium: 1690 },
];

export const respondentActivities: RespondentActivity[] = [
  {
    name: 'Sari Aminah',
    status: 'Aktif',
    lastLog: 'Hari ini',
    adherence: 92,
  },
  {
    name: 'Dewi Lestari',
    status: 'Perlu follow-up',
    lastLog: '3 hari lalu',
    adherence: 68,
  },
  {
    name: 'Nani Rahma',
    status: 'Aktif',
    lastLog: 'Kemarin',
    adherence: 84,
  },
];
