import { Outlet, useLoaderData, useNavigate } from 'react-router-dom';
import Sidebar from '../components/sidebar/Sidebar';
import Header from '../components/header/Header';
import { useEffect } from 'react';
import { shopInfoType } from '../constants/ShopInfo';



const BaseLayout = () => {

  const shopInfo = useLoaderData() as shopInfoType;
  const navigate = useNavigate();
  console.log(shopInfo);

  useEffect(() => {
    if (!shopInfo) {
      navigate('/');
    }
  }, [shopInfo, navigate]);

    return (
      <div>
        <div className="flex">
          <Sidebar/>
          <div className="w-full ml-16 md:ml-56">
            <Header store_name={shopInfo.store_name} logo={shopInfo.logo} email={shopInfo.email} phone = {shopInfo.phone}  adresse= {shopInfo.adresse}/>
            <Outlet />
          </div>
          </div>
        </div>
      );
}

export default BaseLayout