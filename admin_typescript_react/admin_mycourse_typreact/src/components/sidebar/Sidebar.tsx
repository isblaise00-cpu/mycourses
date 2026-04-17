import { Link, useNavigate } from "react-router-dom";
import { MdOutlineCategory, MdOutlineGridView, MdOutlineImage, MdOutlineInventory2, MdOutlineLogout, MdOutlineShoppingCart } from 'react-icons/md';
import { MdOutlineBarChart } from 'react-icons/md';
import { useState } from "react";
import axios from "axios";
import { AUTH_URL } from "../../constants/uri";
import socket from "../../socket/socket";
import { FiUser } from "react-icons/fi";




const Sidebar = () => {

  const [activeLink, setActiveLink] = useState(0);
   const navigate = useNavigate();
  const handleActive = (index : number)=>{
    setActiveLink(index)
  }

  const handleLogout = async () => {
    try {
      const response = await axios.post(`${AUTH_URL}/logout`);
      if (response.data.success) {
        socket.disconnect();
        localStorage.removeItem('token');
        navigate('/');
        console.log('Déconnexion réussie:', response.data.message);
      } else {
        console.error('Erreur lors de la déconnexion:', response.data.message);
      }
    } catch (error) {
      console.error('Erreur lors de la déconnexion:', error);
    }
  }

 const SIDEBAR_ELEMENTS =[
  {id:1, path:"/dashboard", name: "Tableau de bord", icon: MdOutlineBarChart},
  {id:2, path:"/rayon", name: "Rayons", icon: MdOutlineCategory},
  {id:3, path:"/categorie", name: "Catégories", icon: MdOutlineGridView},
  {id:4, path:"/product", name: "Produits", icon: MdOutlineInventory2},
  {id:5, path:"/commande", name: "Commandes", icon: MdOutlineShoppingCart},
  {id:7, path:"/photo", name: "Phototèques", icon: MdOutlineImage},
  {id:7, path:"/profil", name: "Profil", icon: FiUser},
 ]

  return (
    <div className="w-16 md:w-56 fixed left-0 z-10 h-screen pt-3 px-4 bg-gray-100">
      <div className="mb-8 justify-center items-center mx-10">
        <img src="/images/logo.png" alt="" className="hidden md:flex" />
      </div>
<ul className="py-4">
  {
    SIDEBAR_ELEMENTS.map((link, index)=>(
      <li key={index} className={`font-medium rounded-md py-2 px-5 hover:bg-gray-100 hover:text-yellow-600 ${activeLink == index ? "bg-yellow-600 text-white":""}`}>
      <Link to={link.path} className="flex justify-center md:justify-start items-center md:space-x-5" onClick={()=>handleActive(index)}>  
      <span><link.icon /></span>
      <span className={`${activeLink == index ? "text-white":""} text-sm text-gray-500 hover:text-yellow-500 hidden md:flex`}>{link.name}</span>
      </Link>
      </li>
    ))
  }
</ul>
<div className="w-full absolute bottom-5 left-0 px-4 py-2 cursor-pointer text-center">  
<button 
          onClick={handleLogout} 
         className="flex items-center justify-center md:justify-center md:space-x-5 bg-yellow-600 rounded-md p-2 w-full">
 <MdOutlineLogout className="text-white"/>
  <span className="text-sm text-white hidden md:flex">Déconnexion</span>
  </button>
</div>
</div>
  );
}

export default Sidebar