import { Activity, HeartPulse, UsersRound } from 'lucide-react';
import type { Metric } from '@/types/dashboard';

const toneStyles = {
  health: 'bg-emerald-50 text-health ring-emerald-100',
  coral: 'bg-rose-50 text-coral ring-rose-100',
  sky: 'bg-blue-50 text-skydeep ring-blue-100',
};

const icons = {
  health: HeartPulse,
  coral: Activity,
  sky: UsersRound,
};

export function MetricCard({ metric }: { metric: Metric }) {
  const Icon = icons[metric.tone];

  return (
    <article className="rounded-lg border border-slate-200 bg-white p-5 shadow-panel">
      <div className="flex items-start justify-between gap-4">
        <div>
          <p className="text-sm font-medium text-muted">{metric.label}</p>
          <p className="mt-2 text-3xl font-bold tracking-normal text-ink">
            {metric.value}
          </p>
        </div>
        <div className={`rounded-lg p-2 ring-1 ${toneStyles[metric.tone]}`}>
          <Icon aria-hidden="true" size={22} strokeWidth={2.3} />
        </div>
      </div>
      <p className="mt-4 text-sm leading-6 text-muted">{metric.description}</p>
    </article>
  );
}
