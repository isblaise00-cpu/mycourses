import { AiFillEye } from "react-icons/ai";
import { ShopType } from "../../constants/shopType";

const TABLE_HEADS = [
    "Nom du supermarcher",
    "Email",
    "Nom du propriétaire",
    "Téléphone",
    "Adresse",
    "Status",
    "Action",
];

interface ShopListProps {
    shops: ShopType[];
    onView: (shop: ShopType) => void;
   
}

export const ShopTable : React.FC<ShopListProps> = ({ shops, onView }) => {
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
                    {shops.map((shop) => {
                        return (
                            <tr className="bg-white" key={shop.id}>
                                <td className="p-2">{shop.store_name}</td>
                                <td className="p-2">{shop.email}</td>
                                <td className="p-2">{shop.name}</td>
                                <td className="p-2">{shop.phone}</td>
                                <td className="p-2">{shop.adresse}</td>
                                <td className="p-2">
                                    {shop.status === 'non-verifier' ? (
                                        <span className="text-red-700 bg-red-100 text-xs p-1 text-center font-bold rounded-md mx-2">non-vérifier</span>
                                    ) : <span className="text-green-700 bg-green-100 text-center p-1 text-xs font-bold rounded-md mx-2">Vérifier</span>}
                                </td>
                                <td className="p-2 flex gap-2">
                                    <button className="flex gap-1 justify-end items-center text-yellow-600 bg-yellow-100 rounded-md hover:bg-gray-200 px-2 py-1 text-xs" 
                                    onClick={()=>onView(shop)}>
                                        <AiFillEye />voir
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
