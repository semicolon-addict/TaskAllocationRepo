import {
  CartesianGrid,
  Legend,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis
} from 'recharts';
import type { Dashboard } from './types';

export default function TrendChart({ data }: { data: Dashboard['sevenDayTrends'] }) {
  const chartData = [...data].reverse().map((point) => ({
    date: new Date(point.createdAt).toLocaleDateString(undefined, { month: 'short', day: 'numeric' }),
    Risk: point.riskScore,
    Water: point.waterIntakeMl,
    Pain: point.painLevel,
    Temp: point.temperature
  }));

  return (
    <div className="mt-4 h-72">
      <ResponsiveContainer width="100%" height="100%">
        <LineChart data={chartData}>
          <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" />
          <XAxis dataKey="date" tick={{ fontSize: 12 }} />
          <YAxis yAxisId="left" tick={{ fontSize: 12 }} />
          <YAxis yAxisId="right" orientation="right" tick={{ fontSize: 12 }} />
          <Tooltip />
          <Legend />
          <Line yAxisId="left" type="monotone" dataKey="Risk" stroke="#d95f59" strokeWidth={2} dot={false} />
          <Line yAxisId="right" type="monotone" dataKey="Water" stroke="#0b7b7b" strokeWidth={2} dot={false} />
          <Line yAxisId="left" type="monotone" dataKey="Pain" stroke="#f0b44c" strokeWidth={2} dot={false} />
        </LineChart>
      </ResponsiveContainer>
    </div>
  );
}
