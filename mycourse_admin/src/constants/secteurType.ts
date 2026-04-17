export interface SecteurType {
  id: number;
  name: string;
  image_path?: string;
  created_at?: string;
  updated_at?: string;
}

export interface SecteurLoader {
  secteurs: SecteurType[];
}

export interface SecteurResponse {
  message: string;
  secteur?: SecteurType;
  secteurs?: SecteurType[];
}
