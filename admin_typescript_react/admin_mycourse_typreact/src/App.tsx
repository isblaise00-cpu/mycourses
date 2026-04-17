import { createBrowserRouter, RouterProvider, Navigate } from "react-router-dom";
import BaseLayout from "./layout/BaseLayout";
import { Dashboard, Login, ErrorPage, Rayon, Product, Commande, Categorie } from "./screens";
import { FetchData } from "./hooks/FetchData";
import { RayonLoader } from "./hooks/RayonLoader";
import { CategoryLoader } from "./hooks/categoriesLoader";
import { ProductsLoader } from "./hooks/productLoader";
import { Toaster } from 'sonner'
import Phototeque from "./screens/phototeque/phototeque";
import { ImageLoader } from "./hooks/imageLoader";
import { OrderLoader } from "./hooks/orderLoader";
import { DashboardLoader } from "./hooks/dashboardLoader";
import ProfilePage from "./screens/profil/profil";


function App() {

  const router = createBrowserRouter([
    {
      path: "/",
      element: <Login />,
    },
    {
      element: <BaseLayout />,
      loader: FetchData,
      errorElement: <Navigate to="/" />,
      children: [
        {
          path: "dashboard",
          element: <Dashboard />,
          loader : DashboardLoader
        },
        {
          path: "rayon",
          element: <Rayon />,
          loader:RayonLoader
        },
        {
          path: "product",
          element: <Product />,
          loader: ProductsLoader
        },
        {
          path: "commande",
          element: <Commande />,
          loader : OrderLoader
        },
        {
          path: "categorie",
          element: <Categorie />,
          loader : CategoryLoader
        },
        {
          path: "photo",
          element: <Phototeque />,
          loader : ImageLoader
        },
         {
          path: "profil",
          element: <ProfilePage />,
          loader : FetchData
        },
        
      ],
    },
    {path: "*",
      element: <ErrorPage />,
    },
  ]);

  return (
    <div>
<Toaster richColors  position="top-right"/>
<RouterProvider router={router} />
    </div>
    
  )
}

export default App
