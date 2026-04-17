import {  AiFillEye } from "react-icons/ai";

import { DeliveredType } from "../../constants/DelivereType";

const TABLE_HEADS = [
    "Nom",
    "Date de naissance",
    "Téléphone",
    "Email",
    "Adresse",
    "Type",
    "Model",
    "Status",
    "Action"
  ];

  interface DeliveredListProps {
    deliveres: DeliveredType[];
    onView: (delivere: DeliveredType) => void;
   
}
const DeliveryTable : React.FC<DeliveredListProps> = ({ deliveres, onView }) => {
    return (
      <div className="table-auto bg-white rounded-md p-3 my-3">
      <table className="w-full text-sm text-left rtl:text-right ">
        <thead className="text-xs text-yellow-500 bg-gray-100">
            <tr>
              {TABLE_HEADS.map((th, index) => (
                <th scope="col" className="px-2 py-3" key={index}>{th}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {deliveres.map((delivere) => {
              return (
                <tr className="bg-white" key={delivere.id}>
                  <td className="p-2">{delivere.name}</td>
                  <td className="p-2">{delivere.age}</td> 
                  <td className="p-2">{delivere.phone}</td>                         
                  <td className="p-2">{delivere.email}</td>
                  <td className="p-2">{delivere.adresse}</td>
                  <td className="p-2">{delivere.type}</td>
                  <td className="p-2">{delivere.modele}</td>
                  <td className="p-2">
                    {delivere.statut === 'non-verifier' ? (
                        <span className="text-red-700 bg-red-100 text-xs p-1 text-center font-bold rounded-md mx-2">non-vérifier</span>
                    ) : <span className="text-green-700 bg-green-100 text-center p-1 text-xs font-bold rounded-md mx-2">Vérifier</span>}
                  </td>
                  <td className="p-2">
                  <button className="flex gap-1 justify-center items-center text-yellow-600 bg-yellow-100 rounded-md hover:bg-gray-200 px-2 py-1 text-xs" 
                  onClick={()=>onView(delivere)}>
                      <AiFillEye/>Voire
                      </button>
                     
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    )
  }

export default DeliveryTable