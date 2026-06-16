export type Metric = {
  label: string;
  value: string;
  description: string;
  tone: 'health' | 'coral' | 'sky';
};

export type TrendPoint = {
  date: string;
  systolic: number;
  diastolic: number;
  sodium: number;
};

export type RespondentActivity = {
  name: string;
  status: string;
  lastLog: string;
  adherence: number;
};
