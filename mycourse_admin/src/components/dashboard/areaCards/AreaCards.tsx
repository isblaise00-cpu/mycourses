import AreaCard from "./AreaCard";


const AreaCards = () => {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
      <AreaCard
        colors={["#e4e8ef", "#475be8"]}
        percentFillValue={80}
        cardInfo={{
          title: "Ventes du jour",
          value: "$20.4K",
          text: "123 articles vendus.",
        }}
      />
      <AreaCard
        colors={["#e4e8ef", "#4ce13f"]}
        percentFillValue={50}
        cardInfo={{
          title: "Livrer",
          value: "8.2K",
          text: "Commande traiter",
        }}
      />
      <AreaCard
        colors={["#e4e8ef", "#f29a2e"]}
        percentFillValue={40}
        cardInfo={{
          title: "En attente",
          value: "18.2K",
          text: "Commande en attente",
        }}
      />
    </div>
  );
};

export default AreaCards;
