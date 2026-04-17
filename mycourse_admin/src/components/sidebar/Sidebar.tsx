import { useState } from "react";

import { FaShoppingBasket } from "react-icons/fa";

import {
  MdOutlineAttachMoney,
  MdOutlineBarChart,
  MdOutlineDeliveryDining,
  MdOutlineLogout,
  MdOutlineCategory,
  MdOutlineViewModule,
  MdOutlineApps,
  MdSecurity,
} from "react-icons/md";
import { Link } from "react-router-dom";

interface sidebarProps {
  role: string;
 
}

const Sidebar = ({ role }: sidebarProps) => {
  const [activeLink, setActiveLink] = useState(0);
  const handleActive = (index: number) => {
    setActiveLink(index);
  };
  const BASE_ELEMENTS = [
    {
      id: 1,
      path: "/dashboard",
      name: "Tableau de bord",
      icon: MdOutlineBarChart,
    },
    {
      id: 2,
      path: "/supermarcher",
      name: "Supermarcher",
      icon: FaShoppingBasket,
    },
    {
      id: 3,
      path: "/livreur",
      name: "Livreur",
      icon: MdOutlineDeliveryDining,
    },
    {
      id: 4,
      path: "/activites",
      name: "Activités",
      icon: MdOutlineCategory,
    },
    {
      id: 5,
      path: "/rayons",
      name: "Rayons",
      icon: MdOutlineViewModule,
    },
    {
      id: 6,
      path: "/categories",
      name: "Catégories",
      icon: MdOutlineApps,
    },
    {
      id: 7,
      path: "/paiement",
      name: "Paiement Sup",
      icon: MdOutlineAttachMoney,
    },
    {
      id: 8,
      path: "/paiement-livreur",
      name: "Paiement Liv",
      icon: MdOutlineAttachMoney,
    },
    
  ]; const SUPER_ADMIN_ELEMENTS = [
    {
      id: 9,
      path: "/role",
      name: "Rôle",
      icon: MdSecurity,
    },
  ];

  // Combinaison conditionnelle des éléments
  const SIDEBAR_ELEMENTS = role === 'super-admin' 
    ? [...BASE_ELEMENTS, ...SUPER_ADMIN_ELEMENTS]
    : BASE_ELEMENTS;

  return (
    <div className="w-16 md:w-56 fixed left-0 z-10 h-screen border-r pt-3 px-4 bg-white">
      <div className="mb-8 justify-center items-center mx-10">
        <img src="/images/logo.png" alt="" className="hidden md:flex" />
      </div>
      <ul className="py-4">
        {SIDEBAR_ELEMENTS.map((link, index) => (
          <li
            key={index}
            className={`font-medium rounded-md py-2 px-5 hover:bg-gray-100 hover:text-yellow-600 ${
              activeLink == index ? "bg-yellow-600 text-white" : ""
            }`}
          >
            <Link
              to={link.path}
              className="flex justify-center md:justify-start items-center md:space-x-5"
              onClick={() => handleActive(index)}
            >
              <span>{link.icon({})}</span>
              <span
                className={`${
                  activeLink == index ? "text-white" : ""
                } text-sm text-gray-500 hover:text-yellow-500 hidden md:flex`}
              >
                {link.name}
              </span>
            </Link>
          </li>
        ))}
      </ul>
      <div className="w-full absolute bottom-5 left-0 px-4 py-2 cursor-pointer text-center">
        <Link
          to="/"
          className="flex items-center justify-center md:justify-center  md:space-x-5 bg-yellow-600 rounded-md p-2"
        >
          <span className="text-white">
            <MdOutlineLogout />
          </span>
          <span className="text-sm text-white hidden md:flex">Déconnexion</span>
        </Link>
      </div>
    </div>
  );
};

export default Sidebar;
