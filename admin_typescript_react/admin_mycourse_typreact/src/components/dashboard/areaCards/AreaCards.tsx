import { useState } from "react";
import AreaCard from "./AreaCard";


interface StatsProps {
  total_orders: number;
  daily_revenue: number;
  served_orders: number;
  served_revenue: number;
  pending_revenue: number;
  pending_orders: number;
  average_order_value: number;
  completion_rate: number;
}


const AreaCards: React.FC<{ initialCards: StatsProps }> = ({ initialCards }) => {
  const [stats] = useState<StatsProps>({
    ...initialCards,
    pending_revenue: initialCards.daily_revenue - initialCards.served_revenue,
    pending_orders: initialCards.total_orders - initialCards.served_orders,
  });
  const formatPrice = (price: number): string => {
    return `${price.toLocaleString("fr-FR")} F CFA`;
  };

  return (
    <div className="grid grid-cols-1 sm:grid-cols-4 gap-4">
      <AreaCard
        colors={["#e4e8ef", "#475be8"]}
        percentFillValue={100}
        cardInfo={{
          title: "Commandes du jour",
          value: formatPrice(stats.daily_revenue),
          text: `${stats.total_orders} commande(s) reçue(s)`,
        }}
      />
      <AreaCard
        colors={["#e4e8ef", "#4ce13f"]}
        percentFillValue={(stats.served_orders / stats.total_orders) * 100 || 0}
        cardInfo={{
          title: "Servies",
          value: formatPrice(stats.served_revenue),
          text: `${stats.served_orders} commande(s) traitée(s)`,
        }}
      />
      <AreaCard
        colors={["#e4e8ef", "#f29a2e"]}
        percentFillValue={(stats.completion_rate ) || 0}
        cardInfo={{
          title: "Taux de complétion",
          value: `${stats.completion_rate.toFixed(2)}%`,
          text: "Complétion des commandes",
        }}
      />
      <AreaCard
        colors={["#e4e8ef", "#f88a2e"]}
        percentFillValue={(stats.pending_orders / stats.total_orders) * 100 || 0}
        cardInfo={{
          title: "En attente",
          value: formatPrice(stats.pending_revenue),
          text: `${stats.pending_orders} commande(s) en attente`,
        }}
      />
    </div>
  );
};

export default AreaCards;
