import React, { useState } from "react";
import { toast } from "sonner";
import axios from "axios";
import { AUTH_URL } from "../../constants/uri";

interface PasswordResetProps {
  onBackToLogin: () => void;
}

type ResetStep = "email" | "otp" | "password";

const PasswordReset: React.FC<PasswordResetProps> = ({ onBackToLogin }) => {
  const [step, setStep] = useState<ResetStep>("email");
  const [email, setEmail] = useState("");
  const [otp, setOtp] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [isLoading, setIsLoading] = useState(false);

  const handleRequestOTP = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!email) {
      toast.error("Veuillez saisir votre adresse email");
      return;
    }

    setIsLoading(true);
    try {
      await axios.post(`${AUTH_URL}/request-password-reset`, { email });
      toast.success("Code OTP envoyé à votre adresse email");
      setStep("otp");
    } catch (error: any) {
      if (error.response?.status === 404) {
        toast.error("Aucun compte trouvé avec cette adresse email");
      } else if (error.response?.status === 429) {
        toast.error("Trop de tentatives. Veuillez réessayer plus tard");
      } else {
        toast.error("Erreur lors de l'envoi du code OTP");
      }
    } finally {
      setIsLoading(false);
    }
  };

  const handleVerifyOTP = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!otp) {
      toast.error("Veuillez saisir le code OTP");
      return;
    }

    setIsLoading(true);
    try {
      await axios.post(`${AUTH_URL}/verify-otp`, { email, otp });
      toast.success("Code OTP vérifié avec succès");
      setStep("password");
    } catch (error: any) {
      if (error.response?.status === 400) {
        toast.error("Code OTP invalide ou expiré");
      } else {
        toast.error("Erreur lors de la vérification du code OTP");
      }
    } finally {
      setIsLoading(false);
    }
  };

  const handleResetPassword = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newPassword || !confirmPassword) {
      toast.error("Veuillez remplir tous les champs");
      return;
    }

    if (newPassword !== confirmPassword) {
      toast.error("Les mots de passe ne correspondent pas");
      return;
    }

    if (newPassword.length < 6) {
      toast.error("Le mot de passe doit contenir au moins 6 caractères");
      return;
    }

    setIsLoading(true);
    try {
      await axios.post(`${AUTH_URL}/reset-password`, {
        email,
        otp,
        newPassword,
        confirmPassword,
      });
      toast.success("Mot de passe réinitialisé avec succès");
      onBackToLogin();
    } catch (error: any) {
      if (error.response?.status === 400) {
        toast.error("Code OTP invalide ou expiré");
      } else {
        toast.error("Erreur lors de la réinitialisation du mot de passe");
      }
    } finally {
      setIsLoading(false);
    }
  };

  const renderEmailStep = () => (
    <form onSubmit={handleRequestOTP} className="w-full">
      <h1 className="font-bold text-2xl md:text-3xl">Mot de passe oublié</h1>
      <span className="text-xs md:text-sm mb-4 md:mb-8 text-gray-500 block mt-2">
        Entrez votre adresse email pour recevoir un code de réinitialisation
      </span>
      <div className="border-2 w-16 md:w-20 border-yellow-600 my-2 mb-5"></div>

      <input
        className="w-full my-3 px-4 md:px-6 py-2.5 md:py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
        type="email"
        placeholder="Adresse email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        required
      />

      <button
        className="mt-4 md:mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-4 md:mb-6 hover:bg-yellow-600 hover:text-white transition-colors duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
        type="submit"
        disabled={isLoading}
      >
        {isLoading ? "Envoi en cours..." : "Envoyer le code"}
      </button>

      <button
        type="button"
        onClick={onBackToLogin}
        className="w-full text-sm text-gray-500 hover:text-gray-700 transition-colors"
      >
        ← Retour à la connexion
      </button>
    </form>
  );

  const renderOTPStep = () => (
    <form onSubmit={handleVerifyOTP} className="w-full">
      <h1 className="font-bold text-2xl md:text-3xl">Vérification</h1>
      <span className="text-xs md:text-sm mb-4 md:mb-8 text-gray-500 block mt-2">
        Entrez le code à 6 chiffres envoyé à {email}
      </span>
      <div className="border-2 w-16 md:w-20 border-yellow-600 my-2 mb-5"></div>

      <div className="mb-4">
        <input
          className="w-full px-4 md:px-6 py-2.5 md:py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600 text-center text-2xl tracking-widest"
          type="text"
          placeholder="000000"
          value={otp}
          onChange={(e) =>
            setOtp(e.target.value.replace(/\D/g, "").slice(0, 6))
          }
          maxLength={6}
          required
        />
        <p className="text-xs text-gray-500 mt-2 text-center">
          Code à 6 chiffres
        </p>
      </div>

      <button
        className="mt-4 md:mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-4 md:mb-6 hover:bg-yellow-600 hover:text-white transition-colors duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
        type="submit"
        disabled={isLoading || otp.length !== 6}
      >
        {isLoading ? "Vérification..." : "Vérifier le code"}
      </button>

      <div className="text-center space-y-2">
        <button
          type="button"
          onClick={() => setStep("email")}
          className="text-sm text-gray-500 hover:text-gray-700 transition-colors"
        >
          ← Retour
        </button>
        <div className="text-xs text-gray-400">
          Vous n'avez pas reçu le code ?
          <button
            type="button"
            onClick={handleRequestOTP}
            className="text-yellow-600 hover:text-yellow-700 ml-1"
          >
            Renvoyer
          </button>
        </div>
      </div>
    </form>
  );

  const renderPasswordStep = () => (
    <form onSubmit={handleResetPassword} className="w-full">
      <h1 className="font-bold text-2xl md:text-3xl">Nouveau mot de passe</h1>
      <span className="text-xs md:text-sm mb-4 md:mb-8 text-gray-500 block mt-2">
        Choisissez un nouveau mot de passe sécurisé
      </span>
      <div className="border-2 w-16 md:w-20 border-yellow-600 my-2 mb-5"></div>

      <input
        className="w-full my-3 px-4 md:px-6 py-2.5 md:py-3 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
        type="password"
        placeholder="Nouveau mot de passe"
        value={newPassword}
        onChange={(e) => setNewPassword(e.target.value)}
        required
      />

      <input
        className="w-full px-4 md:px-6 py-2.5 md:py-3 mb-2 bg-gray-100 text-sm rounded-xl placeholder:text-sm placeholder:text-gray-600"
        type="password"
        placeholder="Confirmer le mot de passe"
        value={confirmPassword}
        onChange={(e) => setConfirmPassword(e.target.value)}
        required
      />

      <button
        className="mt-4 md:mt-6 p-2 w-full border border-yellow-600 text-yellow-600 rounded-xl mb-4 md:mb-6 hover:bg-yellow-600 hover:text-white transition-colors duration-300 disabled:opacity-50 disabled:cursor-not-allowed"
        type="submit"
        disabled={
          isLoading ||
          !newPassword ||
          !confirmPassword ||
          newPassword !== confirmPassword
        }
      >
        {isLoading ? "Réinitialisation..." : "Réinitialiser le mot de passe"}
      </button>

      <button
        type="button"
        onClick={() => setStep("otp")}
        className="w-full text-sm text-gray-500 hover:text-gray-700 transition-colors"
      >
        ← Retour
      </button>
    </form>
  );

  return (
    <div className="flex flex-col md:flex-row w-full md:w-[90%] lg:w-2/3 max-w-4xl bg-white shadow-2xl rounded-2xl">
      {/* Section de droite avec le gradient */}
      <div className="w-full md:w-2/5 p-4 md:p-5 text-white bg-gradient-to-r from-yellow-600 to-yellow-700 rounded-t-2xl md:rounded-b-none md:rounded-tr-2xl md:rounded-br-2xl md:rounded-bl-2xl py-8 md:py-36 px-6 md:px-12">
        <h2 className="text-2xl md:text-3xl mb-2 font-bold">MyCourses</h2>
        <div className="border-2 w-16 md:w-20 border-white inline-block mb-2"></div>
        <p className="text-xs md:text-sm">
          {step === "email" &&
            "Réinitialisez votre mot de passe en toute sécurité"}
          {step === "otp" && "Vérifiez votre identité avec le code reçu"}
          {step === "password" && "Choisissez un nouveau mot de passe sécurisé"}
        </p>
      </div>

      <div className="flex w-full md:w-3/5 p-6 md:p-12">
        {step === "email" && renderEmailStep()}
        {step === "otp" && renderOTPStep()}
        {step === "password" && renderPasswordStep()}
      </div>
    </div>
  );
};

export default PasswordReset;
