import axios from "axios";
import { DashboardData, LoaderDashboardData } from "../constants/dashboardInfoType";
import { ORDER_URL } from "../constants/uri";
import { FetchData } from "./FetchData";

const createEmptyDashboardData = (): DashboardData => ({
  daily: {
    date: new Date(),
    total_orders: 0,
    daily_revenue: 0,
    served_orders: 0,
    served_revenue: 0,
    average_order_value: 0,
    completion_rate: 0
  },
  currentMonth: {
    data: [],
    currentDayRevenue: 0,
    dailyPercentageChange: 0
  },
  topProducts : []

});



export async function DashboardLoader(): Promise<LoaderDashboardData> {
  try {
    const token = localStorage.getItem('token');
    if (!token) {
      throw new Error('Token non trouvé');
    }

    const shopData = await FetchData();
    if (!shopData || !shopData.id) {
      throw new Error('ID du magasin non trouvé');
    }

    const magasinId = shopData.id;

    const response = await axios.get<DashboardData>(
      `${ORDER_URL}/shops/${magasinId}/daily-stats`,
      {
        headers: {
          Authorization: `Bearer ${token}`
        }
      }
    );

    console.log("Réponse de l'API:", response.data);

    if (!response.data) {
      return {
        stats: createEmptyDashboardData(),
        message: "Aucune donnée disponible",
        magasinId
      };
    }

    const dailyStats = response.data.daily;
    const currentMonthStats = response.data.currentMonth;
    const topProdcutsSelected = response.data.topProducts;

    const transformedStats: DashboardData = {
      daily: {
        total_orders: dailyStats.total_orders,
        daily_revenue: dailyStats.daily_revenue,
        served_orders: dailyStats.served_orders,
        served_revenue: dailyStats.served_revenue,
        average_order_value: dailyStats.average_order_value,
        completion_rate: dailyStats.completion_rate,
        pending_orders: dailyStats.total_orders - dailyStats.served_orders,
        pending_revenue: dailyStats.daily_revenue - dailyStats.served_revenue
      },
      currentMonth: {
        data: currentMonthStats.data,
        currentDayRevenue: currentMonthStats.currentDayRevenue,
        dailyPercentageChange: currentMonthStats.dailyPercentageChange
      },
      topProducts: topProdcutsSelected.map((product) => ({
        product_id: product.product_id,
        product_name: product.product_name,
        total_quantity: product.total_quantity
      })) 
    }

    console.log("Données transformées:", transformedStats);

    return {
      stats: transformedStats,
      magasinId: magasinId,
      message: null
    };

  } catch (error) {
    console.error("Erreur détaillée:", {
      message: error instanceof Error ? error.message : "Erreur inconnue",
      error
    });

    return {
      stats: createEmptyDashboardData(),
      message: "Erreur lors de la récupération des données",
      magasinId: ""
    };
  }
}