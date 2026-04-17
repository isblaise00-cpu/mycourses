import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";
import { loginAdmin } from "../../hooks/Login";

export const Login = () => {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const navigate = useNavigate();

  const handleLogin = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    try {
      const data = await loginAdmin(email, password);
      console.log("Réponse du serveur:", data);
      const { token } = data;
      localStorage.setItem("token", token);
      navigate("/dashboard");
    } catch (error: unknown) {
      if (error instanceof Error) {
        console.log(error.message);
        toast.error(error.message);
      } else {
        console.error("Une erreur inattendue est survenue.");
        toast.error("Une erreur inattendue est survenue.");
      }
    }
  };

  return (
    <>
      <div className="flex flex-col w-full flex-1 px-20 items-center justify-center min-h-screen ">
        <div className=" flex w-2/3 max-w-4xl bg-white shadow-2xl rounded-2xl">
          <div className="flex w-3/5 p-12">
            <form onSubmit={handleLogin} className="w-full">
              <h1 className="font-bold text-3xl">Connexion</h1>
              <span className="text-sm mb-8 text-gray-500">
                Heureux de vous revoir! veuillez entrer vos identifiants.
              </span>
              <div className="border-2 w-20 border-yellow-600 my-2 mb-5"></div>
              <input
                className="w-full my-3 text-black px-6 py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
                type="email"
                placeholder="E-mail"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
              <input
                className="w-full px-6 text-black py-3 mb-2 bg-gray-100  text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
                type="password"
                placeholder="Mot de passe"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
              <button
                type="button"
                onClick={() => navigate("/forgot-password")}
                className="text-sm text-yellow-600 hover:underline"
              >
                Mot de passe oublié ?
              </button>
              <button
                className="mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-6 hover:bg-yellow-600 hover:text-white"
                type="submit"
              >
                Se connecter
              </button>
            </form>
          </div>
          <div className=" w-2/5 p-5 text-white bg-gradient-to-r from-yellow-600 to-yellow-700 rounded-tr-2xl rounded-br-2xl py-36 px-12">
            <h2 className="text-3xl mb-2 font-bold">MyCourses</h2>
            <div className="border-2 w-20 border-white inline-block mb-2"></div>
            <p className="text-sm">
              Gérez efficacement vos produits et optimisez votre supermarché en
              quelques clics !
            </p>
          </div>
        </div>
      </div>
    </>
  );
};