import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
} from "recharts";

import { FaArrowUpLong, FaArrowDownLong } from "react-icons/fa6";

interface DailyRevenue {
  date: string;
  day: number;
  revenue: number;
  percentageChange: number;
}

interface CurrentMonthStats {
  data: DailyRevenue[];
  currentDayRevenue: number;
  dailyPercentageChange: number;
}



const AreaBarChart = ({ currentMonth }: { currentMonth: CurrentMonthStats }) => {

  const formatTooltipValue = (value: number) => {
    return `${value.toLocaleString('fr-FR')} F CFA`;
  };

  const formatYAxisLabel = (value: number) => {
    return `${(value / 1000).toFixed(0)}k`;
  };

  return (
    <div className="bg-white p-4 rounded-xl relative w-full">
      <div className="mb-8">
        <h5 className="mb-3 text-lg font-semibold">Revenue Journalier du Mois</h5>
        <div className="flex items-center gap-4">
          <div className="text-2xl font-bold">
            {currentMonth.currentDayRevenue.toLocaleString('fr-FR')} F CFA
          </div>
          <div className={`flex items-center gap-1 ${currentMonth.dailyPercentageChange >= 0 ? 'text-green-500' : 'text-red-500'}`}>
            {currentMonth.dailyPercentageChange >= 0 ? <FaArrowUpLong /> : <FaArrowDownLong />}
            <p className="text-sm">
              {Math.abs(currentMonth.dailyPercentageChange)}% par rapport à hier
            </p>
          </div>
        </div>
      </div>
      <div className="w-full h-60">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart
            data={currentMonth.data}
            margin={{
              top: 5,
              right: 5,
              left: 0,
              bottom: 5,
            }}
          >
            <XAxis
              padding={{ left: 10 }}
              dataKey="day"
              tickSize={0}
              axisLine={false}
              tick={{
                fill: "#676767",
                fontSize: 14,
              }}
            />
            <YAxis
              padding={{ bottom: 10, top: 10 }}
              tickFormatter={formatYAxisLabel}
              tickCount={6}
              axisLine={false}
              tickSize={0}
              tick={{
                fill: "#676767",
              }}
            />
            <Tooltip
              formatter={formatTooltipValue}
              cursor={{ fill: "transparent" }}
              labelFormatter={(day) => `Jour ${day}`}
            />
            <Bar
              name="Revenu"
              dataKey="revenue"
              fill="#475be8"
              activeBar={false}
              isAnimationActive={false}
              barSize={24}
              radius={[4, 4, 4, 4]}
            />
          </BarChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
};

export default AreaBarChart;