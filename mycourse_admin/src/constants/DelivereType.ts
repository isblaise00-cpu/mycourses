import { OrderType } from "./orderType";

export interface DeliveredType {
    id?: number;
    cnib ?: string;
    photo?: string;
    carte_grise ?: string;
    engin ?: string;
    name: string;
    age: number;
    imm:string;
    phone: string;
    email: string;
    adresse: string;
    type: string;
    modele: string;
    created_at: string;
    statut: string;
    disponibilite : string;
    total_courses: number;
    montant_total: string;
    orders?: OrderType[];
}

export interface deliveryLoader{
    deliveres : DeliveredType[];
    message: string | null;
  }
  
