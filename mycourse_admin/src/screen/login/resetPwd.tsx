import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";
import axios, { isAxiosError } from "axios";
import { RESET_PWD_URL } from "../../constants/uri";



export const ResetPassword = () => {
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const navigate = useNavigate();

  useEffect(() => {
    // Vérifier si l'OTP a été vérifié
    const otpVerified = localStorage.getItem("otpVerified");
    const resetEmail = localStorage.getItem("resetEmail");

    if (!otpVerified || !resetEmail) {
      toast.error("Accès non autorisé. Veuillez recommencer le processus.");
      navigate("/forgot-password");
    }
  }, [navigate]);

  const validatePassword = (password: string) => {
    const minLength = 8;
    const hasUpperCase = /[A-Z]/.test(password);
    const hasLowerCase = /[a-z]/.test(password);
    const hasNumbers = /\d/.test(password);
    const hasSpecialChar = /[!@#$%^&*(),.?":{}|<>]/.test(password);

    if (password.length < minLength) {
      return "Le mot de passe doit contenir au moins 8 caractères";
    }
    if (!hasUpperCase) {
      return "Le mot de passe doit contenir au moins une majuscule";
    }
    if (!hasLowerCase) {
      return "Le mot de passe doit contenir au moins une minuscule";
    }
    if (!hasNumbers) {
      return "Le mot de passe doit contenir au moins un chiffre";
    }
    if (!hasSpecialChar) {
      return "Le mot de passe doit contenir au moins un caractère spécial";
    }
    return null;
  };

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setIsLoading(true);

    // Validation du mot de passe
    const passwordError = validatePassword(newPassword);
    if (passwordError) {
      toast.error(passwordError);
      setIsLoading(false);
      return;
    }

    // Vérifier que les mots de passe correspondent
    if (newPassword !== confirmPassword) {
      toast.error("Les mots de passe ne correspondent pas");
      setIsLoading(false);
      return;
    }

    try {
      const resetEmail = localStorage.getItem("resetEmail");
      
      if (!resetEmail) {
        toast.error("Session expirée. Veuillez recommencer.");
        navigate("/forgot-password");
        return;
      }

      // Appel à l'API backend pour réinitialiser le mot de passe
      const response = await axios.post(`${RESET_PWD_URL}/reset`, {
        email: resetEmail,
        newPassword: newPassword,
      });

      if (response.data.success) {
        // Nettoyer le localStorage
        localStorage.removeItem("resetEmail");
        localStorage.removeItem("otpVerified");

        toast.success("Mot de passe réinitialisé avec succès!");
        
        // Rediriger vers la page de connexion après un court délai
        setTimeout(() => {
          navigate("/");
        }, 1500);
      } else {
        toast.error(response.data.message || "Erreur lors de la réinitialisation");
      }
    } catch (error) {
        console.error("Erreur:", error);
        
        // Vérifier si c'est une erreur axios
        if (isAxiosError(error)) {
          const message = error.response?.data?.message || "Une erreur est survenue";
          toast.error(message);
          
          // Si l'OTP n'est pas vérifié, rediriger vers la vérification
          if (error.response?.status === 403) {
            localStorage.removeItem("otpVerified");
            navigate("/verify-otp");
          }
        } 
        // Vérifier si c'est une Error standard
        else if (error instanceof Error) {
          toast.error(error.message);
        } 
        // Pour les autres types d'erreurs
        else {
          toast.error("Une erreur inattendue est survenue");
        }
      } finally {
        setIsLoading(false);
      }}


  const getPasswordStrength = (password: string) => {
    let strength = 0;
    if (password.length >= 8) strength++;
    if (/[A-Z]/.test(password)) strength++;
    if (/[a-z]/.test(password)) strength++;
    if (/\d/.test(password)) strength++;
    if (/[!@#$%^&*(),.?":{}|<>]/.test(password)) strength++;

    if (strength <= 2) return { label: "Faible", color: "text-red-600", width: "w-1/3" };
    if (strength <= 3) return { label: "Moyen", color: "text-orange-500", width: "w-2/3" };
    return { label: "Fort", color: "text-green-600", width: "w-full" };
  };

  const passwordStrength = getPasswordStrength(newPassword);

  return (
    <div className="flex flex-col w-full flex-1 px-20 items-center justify-center min-h-screen">
      <div className="flex w-2/3 max-w-4xl bg-white shadow-2xl rounded-2xl">
        <div className="flex w-3/5 p-12">
          <div className="w-full">
            <h1 className="font-bold text-3xl">Nouveau mot de passe</h1>
            <span className="text-sm mb-8 text-gray-500">
              Choisissez un mot de passe fort pour sécuriser votre compte.
            </span>
            <div className="border-2 w-20 border-yellow-600 my-2 mb-5"></div>

            <form onSubmit={handleSubmit}>
              <div className="relative">
                <input
                  className="w-full my-3 text-black px-6 py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600 pr-12"
                  type={showPassword ? "text" : "password"}
                  placeholder="Nouveau mot de passe"
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-4 top-1/2 -translate-y-1/2 text-gray-500 hover:text-gray-700"
                >
                  {showPassword ? (
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-5 h-5">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M3.98 8.223A10.477 10.477 0 001.934 12C3.226 16.338 7.244 19.5 12 19.5c.993 0 1.953-.138 2.863-.395M6.228 6.228A10.45 10.45 0 0112 4.5c4.756 0 8.773 3.162 10.065 7.498a10.523 10.523 0 01-4.293 5.774M6.228 6.228L3 3m3.228 3.228l3.65 3.65m7.894 7.894L21 21m-3.228-3.228l-3.65-3.65m0 0a3 3 0 10-4.243-4.243m4.242 4.242L9.88 9.88" />
                    </svg>
                  ) : (
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-5 h-5">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M2.036 12.322a1.012 1.012 0 010-.639C3.423 7.51 7.36 4.5 12 4.5c4.638 0 8.573 3.007 9.963 7.178.07.207.07.431 0 .639C20.577 16.49 16.64 19.5 12 19.5c-4.638 0-8.573-3.007-9.963-7.178z" />
                      <path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                    </svg>
                  )}
                </button>
              </div>

              {newPassword && (
                <div className="mb-4">
                  <div className="flex justify-between items-center mb-1">
                    <span className="text-xs text-gray-500">Force du mot de passe:</span>
                    <span className={`text-xs font-semibold ${passwordStrength.color}`}>
                      {passwordStrength.label}
                    </span>
                  </div>
                  <div className="w-full h-2 bg-gray-200 rounded-full overflow-hidden">
                    <div
                      className={`h-full bg-gradient-to-r from-yellow-600 to-yellow-700 transition-all duration-300 ${passwordStrength.width}`}
                    ></div>
                  </div>
                </div>
              )}

              <div className="relative">
                <input
                  className="w-full my-3 text-black px-6 py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600 pr-12"
                  type={showConfirmPassword ? "text" : "password"}
                  placeholder="Confirmer le mot de passe"
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                  className="absolute right-4 top-1/2 -translate-y-1/2 text-gray-500 hover:text-gray-700"
                >
                  {showConfirmPassword ? (
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-5 h-5">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M3.98 8.223A10.477 10.477 0 001.934 12C3.226 16.338 7.244 19.5 12 19.5c.993 0 1.953-.138 2.863-.395M6.228 6.228A10.45 10.45 0 0112 4.5c4.756 0 8.773 3.162 10.065 7.498a10.523 10.523 0 01-4.293 5.774M6.228 6.228L3 3m3.228 3.228l3.65 3.65m7.894 7.894L21 21m-3.228-3.228l-3.65-3.65m0 0a3 3 0 10-4.243-4.243m4.242 4.242L9.88 9.88" />
                    </svg>
                  ) : (
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" strokeWidth={1.5} stroke="currentColor" className="w-5 h-5">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M2.036 12.322a1.012 1.012 0 010-.639C3.423 7.51 7.36 4.5 12 4.5c4.638 0 8.573 3.007 9.963 7.178.07.207.07.431 0 .639C20.577 16.49 16.64 19.5 12 19.5c-4.638 0-8.573-3.007-9.963-7.178z" />
                      <path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                    </svg>
                  )}
                </button>
              </div>

              <div className="bg-yellow-50 border-l-4 border-yellow-600 p-3 my-4">
                <p className="text-xs text-gray-700">
                  <strong>Le mot de passe doit contenir:</strong>
                </p>
                <ul className="text-xs text-gray-600 mt-2 space-y-1">
                  <li>• Au moins 8 caractères</li>
                  <li>• Une lettre majuscule</li>
                  <li>• Une lettre minuscule</li>
                  <li>• Un chiffre</li>
                  <li>• Un caractère spécial (!@#$%...)</li>
                </ul>
              </div>

              <button
                className="mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-6 hover:bg-yellow-600 hover:text-white disabled:opacity-50 disabled:cursor-not-allowed"
                type="submit"
                disabled={isLoading}
              >
                {isLoading ? "Réinitialisation..." : "Réinitialiser le mot de passe"}
              </button>
            </form>
          </div>
        </div>

        <div className="w-2/5 p-5 text-white bg-gradient-to-r from-yellow-600 to-yellow-700 rounded-tr-2xl rounded-br-2xl py-36 px-12">
          <h2 className="text-3xl mb-2 font-bold">MyCourses</h2>
          <div className="border-2 w-20 border-white inline-block mb-2"></div>
          <p className="text-sm">
            Protégez votre compte avec un mot de passe sécurisé.
          </p>
        </div>
      </div>
    </div>
  );
};