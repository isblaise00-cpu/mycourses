export interface DashboardInfoType {
        date?: Date;
        total_orders: number;
        daily_revenue: number;
        served_orders: number;
        served_revenue: number;
        average_order_value: number;
        completion_rate: number; 
        pending_revenue?: number;
        pending_orders?: number;
}

export interface StatsProps {
    total_orders: number;
    daily_revenue: number;
    served_orders: number;
    served_revenue: number;
    pending_revenue: number;
    pending_orders: number;
    average_order_value: number;
    completion_rate: number;
}

export interface DailyRevenueData {
    date: string;
    day: number;
    revenue: number;
    percentageChange: number;
}

export interface MonthlyStats {
    data: DailyRevenueData[];
    currentDayRevenue: number;
    dailyPercentageChange: number;
}

export interface topProducts{
  product_id : number;
  product_name:string;
  total_quantity : number;

}

export interface DashboardData {
    daily: DashboardInfoType;
    currentMonth: MonthlyStats;
    topProducts: topProducts[];
}

export interface LoaderDashboardData {
    stats: DashboardData;
    message: string | null;
    magasinId: string;
  }