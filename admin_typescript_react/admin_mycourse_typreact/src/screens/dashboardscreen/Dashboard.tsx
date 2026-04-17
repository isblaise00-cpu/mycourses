import AreaCards from "../../components/dashboard/areaCards/AreaCards";
import { useLoaderData } from "react-router-dom";
import { LoaderDashboardData, StatsProps } from "../../constants/dashboardInfoType";
import AreaBarChart from "../../components/dashboard/areaCharts/AreaBarChart";
import AreaProgressChart from "../../components/dashboard/areaCharts/AreaProgressChart";

const Dashboard = () => {
  const { stats: initialCards } = useLoaderData() as LoaderDashboardData;

  const transformedStats: StatsProps = {
    ...initialCards.daily,
    pending_revenue: initialCards.daily.daily_revenue - initialCards.daily.served_revenue,
    pending_orders: initialCards.daily.total_orders - initialCards.daily.served_orders,
  };
  return (
    <div className="p-4">
      <AreaCards initialCards ={transformedStats} />
      <section className="grid grid-cols-1 sm:grid-cols-3 gap-4 my-6">
      <div className="col-span-2">
         <AreaBarChart currentMonth={initialCards.currentMonth}  />
      </div>
      <AreaProgressChart topProduct={initialCards.topProducts}/>
    </section>
    </div>
  );
};

export default Dashboard;
