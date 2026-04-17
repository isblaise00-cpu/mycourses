import { useState } from "react";
import {useLoaderData, useNavigate } from "react-router-dom";
import { userformdata, userType } from "../../constants/userType";
import { toast } from "sonner";
import { LOGIN_URL } from "../../constants/uri";
import axios, { AxiosError } from "axios";
import UserTable from "../../components/users/userTable";
import UserModal from "../../components/users/userModal";


const UserRole = () => {
  const { users } = useLoaderData();
  const [selectedUser, setSelectedUser] = useState<userType | null>(null);
  const [loading, setLoading] = useState(false);
  const [isModalOpen, setIsModalOpen] = useState(false);

  const navigate = useNavigate();

  // Debug: afficher les rayons dans la console
  console.log("users chargés:", users);

  const handleEdit = (user: userType) => {
    setSelectedUser(user);
    setIsModalOpen(true);
  };



  const handleSubmit = async (userData: userformdata) => {
    try {
      setLoading(true);
      const token = localStorage.getItem("token");
      
      if (!selectedUser) {
        toast.error("Aucun utilisateur sélectionné");
        setLoading(false);
        return;
      }
      
      const response = await axios.put(
        `${LOGIN_URL}/role/${selectedUser.id}`,
        {
          // Si vous voulez aussi modifier le nom
          name: userData.name,
          role: userData.role,
        },
        {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
          },
        }
      );
  
      if (response.data.success || response.data.message) {
        toast.success("Rôle modifié avec succès");
      
        navigate(".", { replace: true });
    
        setIsModalOpen(false);
    
      }
      
    } catch (error) {
      const axiosError = error as AxiosError<{
        message?: string;
        success?: boolean;
      }>;
      
      console.error("Erreur modification rôle:", axiosError);
      
      if (axiosError.response?.status === 401) {
        toast.error("Session expirée. Redirection...");
        setTimeout(() => navigate("/login"), 1500);
        return;
      }
      
      if (axiosError.response?.data?.message) {
        toast.error(axiosError.response.data.message);
      } else if (axiosError.message?.includes("Network Error")) {
        toast.error("Problème de connexion. Vérifiez votre réseau.");
      } else {
        toast.error("Échec de la modification du rôle");
      }
      
    } finally {
      setLoading(false);
    }
  };



  return (
    <div className="p-5">

      <UserTable
        users={users}
        onView={handleEdit}
        />

      <UserModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSubmit={handleSubmit}
        user={selectedUser}
        loading={loading}
      />
    </div>
  );
}


export default UserRole 