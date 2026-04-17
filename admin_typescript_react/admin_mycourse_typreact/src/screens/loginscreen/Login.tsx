import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { loginUser } from "../../hooks/login";
import { toast } from "sonner";
import socket from "../../socket/socket";
import PasswordReset from "../../components/auth/PasswordReset";

const Login = () => {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPasswordReset, setShowPasswordReset] = useState(false);
  const navigate = useNavigate();

  useEffect(() => {
    const token = localStorage.getItem("token");
    if (token) {
      socket.connect();
      socket.emit("authenticate", { token, userType: "shop" });
    }
  }, []);

  const handleLogin = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    try {
      const data = await loginUser(email, password);
      console.log("Réponse du serveur:", data);
      const { token, shop } = data;
      localStorage.setItem("token", token);
      socket.connect();

      // Authentifier le client via le socket
      socket.emit("authenticate", {
        token,
        userType: "shop",
      });

      // Attendre la confirmation (bonne UX)
      socket.once(
        "authenticated",
        (response: { success: boolean; userId: string; userType: string }) => {
          console.log("✅ Socket authentifié :", response);
          socket.emit("joinShop", { room: `shop_${shop.id}` });
          navigate("/dashboard");
        }
      );

      socket.once(
        "authError",
        (error: { message: string; reconnect?: boolean }) => {
          console.error("❌ Erreur d'auth socket :", error.message);
          toast.error("Erreur d'authentification socket");
        }
      );
    } catch (error: any) {
      console.log(error.message);
      toast.error(error.message); // Utilisation de toast pour afficher l'erreur
    }
  };
  return (
    <>
      <div className="flex flex-col w-full flex-1 px-4 md:px-8 lg:px-20 items-center justify-center min-h-screen">
        {showPasswordReset ? (
          <PasswordReset onBackToLogin={() => setShowPasswordReset(false)} />
        ) : (
          <div className="flex flex-col md:flex-row w-full md:w-[90%] lg:w-2/3 max-w-4xl bg-white shadow-2xl rounded-2xl">
            {/* Section de droite avec le gradient */}
            <div className="w-full md:w-2/5 p-4 md:p-5 text-white bg-gradient-to-r from-yellow-600 to-yellow-700 rounded-t-2xl md:rounded-b-none md:rounded-tr-2xl md:rounded-br-2xl md:rounded-bl-2xl py-8 md:py-36 px-6 md:px-12">
              <h2 className="text-2xl md:text-3xl mb-2 font-bold">MyCourses</h2>
              <div className="border-2 w-16 md:w-20 border-white inline-block mb-2"></div>
              <p className="text-xs md:text-sm">
                Gérez efficacement vos produits et optimisez votre supermarché
                en quelques clics !
              </p>
            </div>
            {/* Formulaire de connexion */}
            <div className="flex w-full md:w-3/5 p-6 md:p-12">
              <form onSubmit={handleLogin} className="w-full">
                <h1 className="font-bold text-2xl md:text-3xl">Connexion</h1>
                <span className="text-xs md:text-sm mb-4 md:mb-8 text-gray-500 block mt-2">
                  Heureux de vous revoir! veuillez entrer vos identifiants.
                </span>
                <div className="border-2 w-16 md:w-20 border-yellow-600 my-2 mb-5"></div>

                <input
                  className="w-full my-3 px-4 md:px-6 py-2.5 md:py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
                  type="email"
                  placeholder="E-mail"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  required
                />

                <input
                  className="w-full px-4 md:px-6 py-2.5 md:py-3 mb-2 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
                  type="password"
                  placeholder="Mot de passe"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  required
                />

                <button
                  type="button"
                  onClick={() => setShowPasswordReset(true)}
                  className="text-xs md:text-sm text-center block w-full text-yellow-600 hover:text-yellow-700 transition-colors"
                >
                  Mot de passe oublié ?
                </button>

                <button
                  className="mt-4 md:mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-4 md:mb-6 hover:bg-yellow-600 hover:text-white transition-colors duration-300"
                  type="submit"
                >
                  Se connecter
                </button>
              </form>
            </div>
          </div>
        )}
      </div>
    </>
  );
};

export default Login;
