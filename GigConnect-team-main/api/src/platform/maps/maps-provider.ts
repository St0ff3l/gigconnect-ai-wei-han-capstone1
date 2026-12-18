export interface Place {
  /** As shown to the user, e.g. "Kopi Corner, Jalan SS 15/4, Subang Jaya, Selangor". */
  name: string;
  /** WGS 84. */
  latitude: number;
  longitude: number;
  /**
   * The district, e.g. "SS15, Subang Jaya": what a student sees of a job before acceptance
   * (browse-jobs minutes D2). Null when the provider gives none.
   */
  area: string | null;
}

/** Maps port (NFR-10): address search. Changing provider changes one adapter. */
export abstract class MapsProvider {
  /** Up to 5 places in Malaysia that match the text, best first. */
  abstract search(query: string): Promise<Place[]>;
}

/** Rough box around Malaysia (Peninsular, Sabah and Sarawak), to refuse coordinates that are plainly elsewhere. */
export function isInMalaysia(latitude: number, longitude: number): boolean {
  return latitude >= 0.8 && latitude <= 7.6 && longitude >= 99.5 && longitude <= 119.5;
}
