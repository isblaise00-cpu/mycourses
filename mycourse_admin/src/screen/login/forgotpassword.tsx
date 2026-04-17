import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";
import axios, { isAxiosError } from "axios";
import { RESET_PWD_URL } from "../../constants/uri";



export const ForgotPassword = () => {
  const [email, setEmail] = useState("");
  const [isLoading, setIsLoading] = useState(false);
  const navigate = useNavigate();

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setIsLoading(true);

    try {
      // Appel à l'API backend pour demander la réinitialisation
      const response = await axios.post(`${RESET_PWD_URL}/request`, {
        email,
      });

      if (response.data.success) {
        // Stocker l'email pour les étapes suivantes
        localStorage.setItem("resetEmail", email);
        
        toast.success(response.data.message || "Code de vérification envoyé à votre email!");
        navigate("/verify-otp");
      } else {
        toast.error(response.data.message || "Erreur lors de l'envoi de l'email");
      }
    }  catch (error) {
        console.error("Erreur:", error);
        
        // Type guard pour les erreurs Axios
        if (isAxiosError(error)) {
          const message = error.response?.data?.message || "Une erreur est survenue";
          toast.error(message);
        } else if (error instanceof Error) {
          // Erreur JavaScript standard
          toast.error(error.message);
        } else {
          // Autres types d'erreurs
          toast.error("Une erreur inattendue est survenue");
        }
      } finally {
        setIsLoading(false);
      }
  };

  return (
    <div className="flex flex-col w-full flex-1 px-20 items-center justify-center min-h-screen">
      <div className="flex w-2/3 max-w-4xl bg-white shadow-2xl rounded-2xl">
        <div className="flex w-3/5 p-12">
          <div className="w-full">
            <h1 className="font-bold text-3xl">Mot de passe oublié ?</h1>
            <span className="text-sm mb-8 text-gray-500">
              Entrez votre adresse email pour recevoir un code de vérification.
            </span>
            <div className="border-2 w-20 border-yellow-600 my-2 mb-5"></div>
            
            <form onSubmit={handleSubmit}>
              <input
                className="w-full my-3 text-black px-6 py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
                type="email"
                placeholder="E-mail"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
              
              <button
                className="mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-6 hover:bg-yellow-600 hover:text-white disabled:opacity-50 disabled:cursor-not-allowed"
                type="submit"
                disabled={isLoading}
              >
                {isLoading ? "Envoi en cours..." : "Envoyer le code"}
              </button>
              
              <button
                type="button"
                onClick={() => navigate("/")}
                className="text-sm text-yellow-600 hover:underline w-full text-center"
              >
                ← Retour à la connexion
              </button>
            </form>
          </div>
        </div>
        
        <div className="w-2/5 p-5 text-white bg-gradient-to-r from-yellow-600 to-yellow-700 rounded-tr-2xl rounded-br-2xl py-36 px-12">
          <h2 className="text-3xl mb-2 font-bold">MyCourses</h2>
          <div className="border-2 w-20 border-white inline-block mb-2"></div>
          <p className="text-sm">
            Sécurisez votre compte en quelques étapes simples.
          </p>
        </div>
      </div>
    </div>
  );
};