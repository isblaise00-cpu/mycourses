import axios from "axios";
import { LOGIN_URL } from "../constants/uri";
import { userLoader } from "../constants/userType";

export const UserLoader = async (): Promise<userLoader> => {
    try {
      const response = await axios.get(`${LOGIN_URL}/users`, {
       
      });
  console.log("users recuperer", response.data.users)
      if (response.data && response.data.users) {
        return {
          users: response.data.users,
        };
      }
  
      return {
        users: [],
      };
    } catch (error) {
      console.error("Erreur lors du chargement des users:", error);
      return {
        users: [],
      };
    }
  };
  