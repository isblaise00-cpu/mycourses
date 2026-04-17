import { useEffect, useState } from "react";
import { Outlet, useLoaderData, useNavigate } from "react-router-dom";
import Sidebar from "../components/sidebar/Sidebar";
import Header from "../components/header/header";
import { AdminInfoType } from "../constants/AdminInfoType";
import axios from "axios";
import { ORDER_URL } from "../constants/uri";

export const BaseLayout = () => {
  const AdminInfo = useLoaderData() as AdminInfoType;
  const [solde, setSolde] = useState<number | null>(null);
  const navigate = useNavigate();

  useEffect(() => {
    if (!AdminInfo) {
      navigate("/");
    }
  }, [AdminInfo, navigate]);

  useEffect(() => {
    async function fetchSolde() {
      try {
        const response = await axios.get(`${ORDER_URL}/total/all`);
        if (response.data.success) {
          console.log("solde récupéré", response.data.total);
          setSolde(response.data.total);
        }
      } catch (err: unknown) {
        if (axios.isAxiosError(err)) {
          console.error(
            err.message || "Erreur lors de la récupération du solde"
          );
        } else if (err instanceof Error) {
          console.error(
            err.message || "Erreur lors de la récupération du solde"
          );
        } else {
          console.error("Erreur lors de la récupération du solde");
        }
      }
    }

    fetchSolde();
  }, []);

  return (
    <div>
      <div className="flex">
        <Sidebar role = {AdminInfo.role} />
        <div className="w-full ml-16 md:ml-56">
          <Header name={AdminInfo.name} solde={solde} />
          <Outlet />
        </div>
      </div>
    </div>
  );
};
