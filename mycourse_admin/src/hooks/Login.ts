import { toast } from "sonner";
import { LOGIN_URL } from "../constants/uri";
import axios from "axios";

export const loginAdmin = async (email: string, password: string) => {
  try {
    const response = await axios.post(`${LOGIN_URL}/admin-login`, {
      email,
      password,
    });
    if (response.data.success) {
      toast.success(response.data.message);
      return response.data;
    } else {
      throw new Error(response.data.message || "Erreur lors de la connexion");
    }
  } catch (error: unknown) {
    if (axios.isAxiosError(error)) {
      if (error.response) {
        if (error.response.status === 403) {
          throw new Error("Accès refusé");
        } else if (error.response.status === 401) {
          throw new Error("Identifiants invalides");
        } else {
          throw new Error("Erreur du serveur");
        }
      } else if (error.request) {
        throw new Error("Vérifiez votre connexion internet.");
      } else {
        throw new Error("Une erreur est survenue lors de la requête.");
      }
    } else {
      throw new Error("Une erreur inattendue est survenue.");
    }
  }
};
