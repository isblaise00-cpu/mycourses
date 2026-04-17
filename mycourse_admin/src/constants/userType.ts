export interface userType {
    id: number;
    name: string;
    email: string;
    phone: number;
    adresse: string;
    role : string;
  }
  
  export interface userLoader {
    users: userType[];
  }

  export interface userformdata{
    name: string;
    role : string
  }