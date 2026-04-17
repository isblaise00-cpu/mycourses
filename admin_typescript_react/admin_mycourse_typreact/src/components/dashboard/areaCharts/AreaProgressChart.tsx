import { topProducts } from "../../../constants/dashboardInfoType"; 

interface topSellingProps {
  topProduct : topProducts[];
}

const AreaProgressChart : React.FC <topSellingProps> = ({topProduct}) => {
  return (
    <div className="p-6 rounded-xl bg-white">
      <div className="progress-bar-info">
        <h4 className="text-xl font-bold mb-4">Les plus vendus</h4>
      </div>
      <div>
        {topProduct.map((top) => {
          return (
            <div className="progress-bar-item" key={top.product_id}>
              <div className="flex items-center justify-between gap-2 mb-2">
                <p className="font-semibold">{top.product_name}</p>
                <p className="font-semibold">
                  {top.total_quantity}
                </p>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
};

export default AreaProgressChart;
