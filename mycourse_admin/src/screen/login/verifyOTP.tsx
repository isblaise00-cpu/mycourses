import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { toast } from "sonner";
import axios from "axios";
import { RESET_PWD_URL } from "../../constants/uri";

// Configurez votre URL d'API ici

export const VerifyOTP = () => {
  const [otp, setOtp] = useState(["", "", "", "", "", ""]);
  const [isLoading, setIsLoading] = useState(false);
  const [timeLeft, setTimeLeft] = useState(600); // 10 minutes en secondes
  const navigate = useNavigate();

  useEffect(() => {
    // Vérifier si l'email existe
    const resetEmail = localStorage.getItem("resetEmail");

    if (!resetEmail) {
      toast.error("Session expirée. Veuillez recommencer.");
      navigate("/forgot-password");
      return;
    }

    // Timer countdown
    const timer = setInterval(() => {
      setTimeLeft((prev) => {
        if (prev <= 1) {
          clearInterval(timer);
          toast.error("Le code a expiré.");
          navigate("/forgot-password");
          return 0;
        }
        return prev - 1;
      });
    }, 1000);

    return () => clearInterval(timer);
  }, [navigate]);

  const handleChange = (index: number, value: string) => {
    if (!/^\d*$/.test(value)) return; // Accepter uniquement les chiffres

    const newOtp = [...otp];
    newOtp[index] = value.slice(-1); // Prendre seulement le dernier caractère
    setOtp(newOtp);

    // Passer automatiquement au champ suivant
    if (value && index < 5) {
      const nextInput = document.getElementById(`otp-${index + 1}`);
      nextInput?.focus();
    }
  };

  const handleKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Backspace" && !otp[index] && index > 0) {
      const prevInput = document.getElementById(`otp-${index - 1}`);
      prevInput?.focus();
    }
  };

  const handlePaste = (e: React.ClipboardEvent<HTMLInputElement>) => {
    e.preventDefault();
    const pastedData = e.clipboardData.getData("text").slice(0, 6);
    if (!/^\d+$/.test(pastedData)) return;

    const newOtp = [...otp];
    pastedData.split("").forEach((char, index) => {
      if (index < 6) newOtp[index] = char;
    });
    setOtp(newOtp);

    // Focus sur le dernier champ rempli
    const lastFilledIndex = Math.min(pastedData.length - 1, 5);
    document.getElementById(`otp-${lastFilledIndex}`)?.focus();
  };

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setIsLoading(true);

    const enteredOTP = otp.join("");
    const resetEmail = localStorage.getItem("resetEmail");

    if (enteredOTP.length !== 6) {
      toast.error("Veuillez entrer le code complet");
      setIsLoading(false);
      return;
    }

    if (!resetEmail) {
      toast.error("Session expirée. Veuillez recommencer.");
      navigate("/forgot-password");
      return;
    }

    try {
      // Appel à l'API backend pour vérifier l'OTP
      const response = await axios.post(`${RESET_PWD_URL}/verify-otp`, {
        email: resetEmail,
        otp: enteredOTP,
      });

      if (response.data.success) {
        toast.success("Code vérifié avec succès!");
        // Marquer l'OTP comme vérifié
        localStorage.setItem("otpVerified", "true");
        navigate("/reset-password");
      } else {
        toast.error(response.data.message || "Code incorrect");
        setOtp(["", "", "", "", "", ""]);
        document.getElementById("otp-0")?.focus();
      }
    } catch (error) {
        console.error("Erreur:", error);
        
        // Vérifier si c'est une erreur Axios
        if (
          error &&
          typeof error === 'object' &&
          'response' in error
        ) {
          const axiosError = error as {
            response?: {
              data?: {
                message?: string;
              };
            };
            request?: unknown;
          };
          
          const message = axiosError.response?.data?.message || "Code incorrect. Veuillez réessayer.";
          toast.error(message);
        } 
        // Vérifier si c'est une erreur réseau (request existe mais pas response)
        else if (
          error &&
          typeof error === 'object' &&
          'request' in error
        ) {
          toast.error("Impossible de contacter le serveur. Vérifiez votre connexion.");
        } 
        // Erreur générale
        else {
          const err = error as { message?: string } | string;
          const errorMessage = typeof err === 'string' 
            ? err 
            : err?.message || "Une erreur inattendue est survenue";
          toast.error(errorMessage);
        }
        
        setOtp(["", "", "", "", "", ""]);
        document.getElementById("otp-0")?.focus();
      } finally {
        setIsLoading(false);
      }
  };

  const formatTime = (seconds: number) => {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, "0")}`;
  };

  return (
    <div className="flex flex-col w-full flex-1 px-20 items-center justify-center min-h-screen">
      <div className="flex w-2/3 max-w-4xl bg-white shadow-2xl rounded-2xl">
        <div className="flex w-3/5 p-12">
          <div className="w-full">
            <h1 className="font-bold text-3xl">Vérification</h1>
            <span className="text-sm mb-8 text-gray-500">
              Entrez le code à 6 chiffres envoyé à votre adresse email.
            </span>
            <div className="border-2 w-20 border-yellow-600 my-2 mb-5"></div>

            <form onSubmit={handleSubmit}>
              <div className="flex gap-3 justify-center my-8">
                {otp.map((digit, index) => (
                  <input
                    key={index}
                    id={`otp-${index}`}
                    type="text"
                    inputMode="numeric"
                    maxLength={1}
                    value={digit}
                    onChange={(e) => handleChange(index, e.target.value)}
                    onKeyDown={(e) => handleKeyDown(index, e)}
                    onPaste={index === 0 ? handlePaste : undefined}
                    className="w-14 h-14 text-center text-2xl font-bold text-black bg-gray-100 rounded-xl border-2 border-gray-300 focus:border-yellow-600 focus:outline-none"
                    required
                  />
                ))}
              </div>

              <div className="text-center mb-6">
                <p className="text-sm text-gray-500">
                  Code valide pendant:{" "}
                  <span className="font-bold text-yellow-600">
                    {formatTime(timeLeft)}
                  </span>
                </p>
              </div>

              <button
                className="mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-6 hover:bg-yellow-600 hover:text-white disabled:opacity-50 disabled:cursor-not-allowed"
                type="submit"
                disabled={isLoading || otp.some((digit) => !digit)}
              >
                {isLoading ? "Vérification..." : "Vérifier le code"}
              </button>

              <div className="text-center">
                <button
                  type="button"
                  onClick={() => {
                    localStorage.removeItem("resetEmail");
                    localStorage.removeItem("otpVerified");
                    navigate("/forgot-password");
                  }}
                  className="text-sm text-yellow-600 hover:underline"
                >
                  Renvoyer un nouveau code
                </button>
              </div>
            </form>
          </div>
        </div>

        <div className="w-2/5 p-5 text-white bg-gradient-to-r from-yellow-600 to-yellow-700 rounded-tr-2xl rounded-br-2xl py-36 px-12">
          <h2 className="text-3xl mb-2 font-bold">MyCourses</h2>
          <div className="border-2 w-20 border-white inline-block mb-2"></div>
          <p className="text-sm">
            Vérifiez votre identité pour sécuriser votre compte.
          </p>
        </div>
      </div>
    </div>
  );
};