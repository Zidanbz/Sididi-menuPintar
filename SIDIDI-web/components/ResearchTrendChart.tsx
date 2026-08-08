'use client';

import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import type { TrendPoint } from '@/types/dashboard';

export function ResearchTrendChart({ data }: { data: TrendPoint[] }) {
  return (
    <ResponsiveContainer width="100%" height={320}>
      <LineChart data={data} margin={{ top: 12, right: 12, bottom: 0, left: 0 }}>
        <CartesianGrid stroke="#E2ECE7" strokeDasharray="4 4" />
        <XAxis dataKey="date" tickLine={false} axisLine={false} />
        <YAxis tickLine={false} axisLine={false} width={36} />
        <Tooltip
          contentStyle={{
            borderRadius: 8,
            border: '1px solid #E2ECE7',
            boxShadow: '0 18px 48px rgba(23, 59, 52, 0.08)',
          }}
        />
        <Line
          type="monotone"
          dataKey="systolic"
          name="Sistolik"
          stroke="#EB7A59"
          strokeWidth={3}
          dot={false}
        />
        <Line
          type="monotone"
          dataKey="diastolic"
          name="Diastolik"
          stroke="#4B6FB5"
          strokeWidth={3}
          dot={false}
        />
      </LineChart>
    </ResponsiveContainer>
  );
}
