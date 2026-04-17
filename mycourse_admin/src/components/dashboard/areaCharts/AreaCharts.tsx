import AreaBarChart from "./AreaBarChart"
import AreaProgressChart from "./AreaProgressChart"

const AreaCharts = () => {
  return (
    <section className="grid grid-cols-1 sm:grid-cols-3 gap-4 my-6">
      <div className="col-span-2">
         <AreaBarChart  />
      </div>
      <AreaProgressChart />
    </section>
  )
} 

export default AreaCharts
