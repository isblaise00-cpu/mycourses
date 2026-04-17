import {
  createBrowserRouter,
  Navigate,
  RouterProvider,
} from "react-router-dom";
import { Toaster } from "sonner";
import { BaseLayout } from "./layout/BaseLayout";
import { Login } from "./screen/login/Login";
import { Shop } from "./screen/shop/Shop";
import { Delivery } from "./screen/deliver/Delivery";
import Dashboard from "./screen/dashboard/Dashboard";
import { FetchData } from "./hooks/FetchData";
import Paiement from "./screen/paiement/paiement";
import { shopLoader } from "./hooks/shop_loader";
import { deliverLoader } from "./hooks/deliver_loader";
import PaiementLivreur from "./screen/paiement_liveur/paiement_livruer";
import { Activites } from "./screen/activites/Activites";
import { secteurLoader } from "./hooks/secteur_loader";
import { Rayons } from "./screen/rayons/Rayons";
import { rayonsCombinedLoader } from "./hooks/rayons_combined_loader";
import { Categories } from "./screen/categories/Categories";
import { categoriesLoader } from "./hooks/categories_loader";
import UserRole from "./screen/users/user";
import { UserLoader } from "./hooks/load_users";
import { ForgotPassword } from "./screen/login/forgotpassword";
import { VerifyOTP } from "./screen/login/verifyOTP";
import { ResetPassword } from "./screen/login/resetPwd";

function App() {
  const router = createBrowserRouter([
    {
      path: "/",
      element: <Login />,
    },
    {
      path: "/forgot-password",
      element: <ForgotPassword />,
    },
    {
      path: "/verify-otp",
      element: <VerifyOTP />,
    },
    {
      path: "/reset-password",
      element: <ResetPassword />,
    },
    {
      element: <BaseLayout />,
      loader: FetchData,
      errorElement: <Navigate to="/" />,
      children: [
        {
          path: "dashboard",
          element: <Dashboard />,
        },
        {
          path: "supermarcher",
          element: <Shop />,
          loader: shopLoader,
        },
        {
          path: "livreur",
          element: <Delivery />,
          loader: deliverLoader,
        },
        {
          path: "activites",
          element: <Activites />,
          loader: secteurLoader,
        },
        {
          path: "rayons",
          element: <Rayons />,
          loader: rayonsCombinedLoader,
        },
        {
          path: "categories",
          element: <Categories />,
          loader: categoriesLoader,
        },
        {
          path: "paiement",
          element: <Paiement />,
          loader: shopLoader,
        },
        {
          path: "paiement-livreur",
          element: <PaiementLivreur />,
          loader: deliverLoader,
        },
        {
          path: "role",
          element: <UserRole />,
          loader: UserLoader,
        },
      ],
    },
  ]);

  return (
    <div>
      <Toaster richColors position="top-right" />
      <RouterProvider router={router} />
    </div>
  );
}

export default App;
