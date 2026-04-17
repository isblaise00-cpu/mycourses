import { useState, useEffect } from "react";
import RegistrationChart from "../../components/dashboard/RegistrationChart";
import OrdersTable from "../../components/dashboard/OrdersTable";
import {
  FaUsers,
  FaStore,
  FaMotorcycle,
  FaExclamationTriangle,
  FaArrowUp,
} from "react-icons/fa";
import axios from "axios";
import {
  AUTH_URL,
  DELIVER_URL,
  ORDER_URL,
  USERS_URL,
} from "../../constants/uri";
import { toast } from "sonner";

interface DashboardStats {
  totalShops: number;
  verifiedShops: number;
  pendingShops: number;
  totalDeliverers: number;
  verifiedDeliverers: number;
  pendingDeliverers: number;
  totalUsers: number;
  totalPayments: number;
  totalRevenue: number;
  recentOrders: number;
  pendingOrders: number;
}

interface RegistrationData {
  date: string;
  shops: number;
  deliverers: number;
  total: number;
}

interface Order {
  id: number;
  ref: string;
  users_id: number;
  total: number;
  code_retrait: string;
  adresse: string;
  livraison: string;
  shop_id: number;
  created_at: string;
  user_name: string;
  shop_name: string;
  total_products: number;
  products: Array<{
    id: number;
    name: string;
    price: number;
    rayon_id: number;
    categorie_id: number;
    nb: number;
    shop_id: number;
    rayon_name: string;
    category_name: string;
  }>;
}

const Dashboard = () => {
  const [stats, setStats] = useState<DashboardStats>({
    totalShops: 0,
    verifiedShops: 0,
    pendingShops: 0,
    totalDeliverers: 0,
    verifiedDeliverers: 0,
    pendingDeliverers: 0,
    totalUsers: 0,
    totalPayments: 0,
    totalRevenue: 0,
    recentOrders: 0,
    pendingOrders: 0,
  });
  const [registrationData, setRegistrationData] = useState<RegistrationData[]>(
    []
  );
  const [orders, setOrders] = useState<Order[]>([]);
  const [loading, setLoading] = useState(true);
  const [showScrollTop, setShowScrollTop] = useState(false);

  useEffect(() => {
    fetchDashboardStats();
  }, []);

  useEffect(() => {
    const handleScroll = () => {
      setShowScrollTop(window.scrollY > 300);
    };

    window.addEventListener("scroll", handleScroll);
    return () => window.removeEventListener("scroll", handleScroll);
  }, []);

  const scrollToTop = () => {
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  const fetchDashboardStats = async () => {
    try {
      setLoading(true);

      // Récupérer les statistiques des shops
      const shopsResponse = await axios.get(`${AUTH_URL}/shop-list`);
      const shops = shopsResponse.data.shops || [];

      // Récupérer les statistiques des livreurs
      const deliverersResponse = await axios.get(`${DELIVER_URL}/all`);
      const deliverers = deliverersResponse.data.deliveres || [];

      // Récupérer le nombre total d'utilisateurs
      const usersResponse = await axios.get(`${USERS_URL}/total-users`);
      const totalUsers = usersResponse.data.total_users || 0;

      const verifiedShops = shops.filter(
        (shop: { status: string }) => shop.status === "verifier"
      ).length;
      const pendingShops = shops.filter(
        (shop: { status: string }) => shop.status === "non-verifier"
      ).length;

      const verifiedDeliverers = deliverers.filter(
        (deliverer: { statut: string }) => deliverer.statut === "verifier"
      ).length;
      const pendingDeliverers = deliverers.filter(
        (deliverer: { statut: string }) => deliverer.statut === "non-verifier"
      ).length;

      setStats({
        totalShops: shops.length,
        verifiedShops,
        pendingShops,
        totalDeliverers: deliverers.length,
        verifiedDeliverers,
        pendingDeliverers,
        totalUsers,
        totalPayments: 0,
        totalRevenue: 0,
        recentOrders: 0,
        pendingOrders: 0,
      });

      // Générer des données d'évolution des inscriptions (7 derniers jours)
      const generateRegistrationData = () => {
        const data: RegistrationData[] = [];
        for (let i = 6; i >= 0; i--) {
          const date = new Date();
          date.setDate(date.getDate() - i);
          data.push({
            date: date.toISOString().split("T")[0],
            shops: Math.floor(Math.random() * 5) + 1,
            deliverers: Math.floor(Math.random() * 3) + 1,
            total: 0,
          });
        }
        // Calculer le total pour chaque jour
        data.forEach((item) => {
          item.total = item.shops + item.deliverers;
        });
        setRegistrationData(data);
      };

      // Récupérer les vraies commandes depuis l'API
      try {
        const ordersResponse = await axios.get(`${ORDER_URL}`);
        if (ordersResponse.data.success) {
          setOrders(ordersResponse.data.orders);
        } else {
          console.error(
            "Erreur lors de la récupération des commandes:",
            ordersResponse.data.message
          );
          setOrders([]);
        }
      } catch (error) {
        console.error("Erreur lors de la récupération des commandes:", error);
        setOrders([]);
      }

      generateRegistrationData();
    } catch (error) {
      console.error("Erreur lors du chargement des statistiques:", error);
      toast.error("Erreur lors du chargement des données");
    } finally {
      setLoading(false);
    }
  };

  const StatCard = ({
    title,
    value,
    icon: Icon,
    color,
    subtitle,
  }: {
    title: string;
    value: string | number;
    icon: React.ComponentType<{ className?: string }>;
    color: string;
    subtitle?: string;
  }) => (
    <div className="bg-white rounded-xl p-6 shadow-sm border border-gray-100">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm font-medium text-gray-600">{title}</p>
          <p className="text-2xl font-bold text-gray-900 mt-2">{value}</p>
          {subtitle && <p className="text-xs text-gray-500 mt-1">{subtitle}</p>}
        </div>
        <div className={`p-3 rounded-full ${color}`}>
          <Icon className="w-6 h-6 text-white" />
        </div>
      </div>
    </div>
  );

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-yellow-600"></div>
      </div>
    );
  }

  return (
    <div className="h-screen overflow-y-auto bg-gray-50">
      <div className="p-6 space-y-6 pb-20">
        {/* En-tête du dashboard */}
        <div className="flex flex-col md:flex-row justify-between items-start md:items-center bg-white rounded-xl p-6 shadow-sm border border-gray-100">
          <div>
            <h1 className="text-3xl font-bold text-gray-900">
              Tableau de bord
            </h1>
            <p className="text-gray-600 mt-2">
              Vue d'ensemble de votre plateforme
            </p>
          </div>
          <div className="mt-4 md:mt-0">
            <button
              onClick={fetchDashboardStats}
              className="bg-yellow-600 text-white px-4 py-2 rounded-lg hover:bg-yellow-700 transition-colors"
            >
              Actualiser
            </button>
          </div>
        </div>

        {/* Statistiques principales */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          <StatCard
            title="Supermarchés"
            value={stats.totalShops}
            icon={FaStore}
            color="bg-blue-500"
            subtitle={`${stats.verifiedShops} vérifiés, ${stats.pendingShops} en attente`}
          />
          <StatCard
            title="Livreurs"
            value={stats.totalDeliverers}
            icon={FaMotorcycle}
            color="bg-green-500"
            subtitle={`${stats.verifiedDeliverers} vérifiés, ${stats.pendingDeliverers} en attente`}
          />
          <StatCard
            title="Utilisateurs"
            value={stats.totalUsers}
            icon={FaUsers}
            color="bg-orange-500"
            subtitle="Total des utilisateurs"
          />
        </div>

        {/* Alertes */}
        {(stats.pendingShops > 0 || stats.pendingDeliverers > 0) && (
          <div className="bg-yellow-50 border border-yellow-200 rounded-xl p-6">
            <div className="flex items-center space-x-3">
              <FaExclamationTriangle className="w-6 h-6 text-yellow-600" />
              <div>
                <h3 className="font-semibold text-yellow-800">
                  Comptes en attente de validation
                </h3>
                <p className="text-yellow-700 mt-1">
                  {stats.pendingShops > 0 &&
                    `${stats.pendingShops} supermarché(s) `}
                  {stats.pendingShops > 0 &&
                    stats.pendingDeliverers > 0 &&
                    "et "}
                  {stats.pendingDeliverers > 0 &&
                    `${stats.pendingDeliverers} livreur(s) `}
                  en attente de validation
                </p>
              </div>
            </div>
          </div>
        )}

        {/* Graphique d'évolution des inscriptions */}
        <RegistrationChart data={registrationData} />

        {/* Tableau des commandes */}
        <OrdersTable orders={orders} />
      </div>

      {/* Bouton retour en haut */}
      {showScrollTop && (
        <button
          onClick={scrollToTop}
          className="fixed bottom-6 right-6 bg-yellow-600 text-white p-3 rounded-full shadow-lg hover:bg-yellow-700 transition-all duration-300 z-50"
          aria-label="Retour en haut"
        >
          <FaArrowUp className="w-5 h-5" />
        </button>
      )}
    </div>
  );
};

export default Dashboard;
