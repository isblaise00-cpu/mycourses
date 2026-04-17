import { AUTH_URL } from "../constants/uri";
import axios from 'axios';

export const loginUser = async (email:string, password:string) => {
    try {
      const response = await axios.post(`${AUTH_URL}/login`, { email, password });
      return response.data; // Retourner les données de la réponse
    } catch (error:any) {
      if (error.response) {
        if (error.response.status === 403) {
          throw new Error('Votre compte n\'est pas autorisé à se connecter');
        } else if (error.response.status === 401) {
          throw new Error('Identifiants invalides');
        } else {
          throw new Error('Erreur du serveur');
        }
      } else if (error.request) {
        throw new Error('Vérifiez votre connexion internet.');
      } else {
        throw new Error('Une erreur est survenue lors de la requête.');
      }
    }
  };