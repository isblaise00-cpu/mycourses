const data = [
  {
    id: 1,
    name: "Jeans",
    percentValues: 70,
  },
  {
    id: 2,
    name: "Shirts",
    percentValues: 40,
  },
  {
    id: 3,
    name: "Belts",
    percentValues: 60,
  },
  {
    id: 4,
    name: "Caps",
    percentValues: 80,
  },
  {
    id: 5,
    name: "Others",
    percentValues: 20,
  },
];

const AreaProgressChart = () => {
  return (
    <div className="p-6 rounded-xl bg-white">
      <div className="progress-bar-info">
        <h4 className="text-xl font-semibold mb-4">Les plus vendus</h4>
      </div>
      <div className="grid gap-4">
        {data?.map((progressbar) => {
          return (
            <div className="progress-bar-item" key={progressbar.id}>
              <div className="flex items-center justify-between gap-2 mb-2">
                <p className="font-semibold">{progressbar.name}</p>
                <p className="font-semibold">
                  {progressbar.percentValues}
                </p>
              </div>
              <div className="w-full h-3 rounded-xl relative">
                <div
                  className="absolute top-0 left-0 h-full w-0 rounded-full"
                  style={{
                    width: `${progressbar.percentValues}%`,
                  }}
                ></div>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
};

export default AreaProgressChart;
