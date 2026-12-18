import { MapsProvider, type Place } from './maps-provider.js';

interface NominatimResult {
  display_name: string;
  lat: string;
  lon: string;
  address?: Record<string, string | undefined>;
}

/**
 * The district from Nominatim's address parts: the neighbourhood-level name and the town,
 * e.g. "SS15, Subang Jaya". Never the road or the house number (browse-jobs minutes D2).
 */
export function areaOf(address: NominatimResult['address']): string | null {
  if (!address) return null;
  const local = address.suburb ?? address.quarter ?? address.city_district ?? address.neighbourhood;
  const town = address.city ?? address.town ?? address.village ?? address.municipality ?? address.county;
  const parts = [local, town].filter((p): p is string => !!p);
  const unique = parts.filter((p, i) => parts.indexOf(p) === i);
  if (unique.length) return unique.join(', ');
  return address.state ?? null;
}

/**
 * OpenStreetMap's Nominatim search (leader decision D10, 16 Nov 2026). Its usage policy
 * (https://operations.osmfoundation.org/policies/nominatim/) asks for an identifying
 * User-Agent, at most one request a second, cached results and no search-as-you-type;
 * PlacesService does the pacing and the caching.
 */
export class NominatimMapsProvider extends MapsProvider {
  constructor(
    private readonly userAgent: string,
    private readonly baseUrl = 'https://nominatim.openstreetmap.org',
  ) {
    super();
  }

  async search(query: string): Promise<Place[]> {
    const url = new URL('/search', this.baseUrl);
    url.search = new URLSearchParams({ q: query, format: 'jsonv2', countrycodes: 'my', limit: '5', addressdetails: '1' }).toString();
    const response = await fetch(url, {
      headers: { 'User-Agent': this.userAgent, 'Accept-Language': 'en' },
      signal: AbortSignal.timeout(8000),
    });
    if (!response.ok) throw new Error(`Nominatim answered ${response.status}`);
    const results = (await response.json()) as NominatimResult[];
    return results.map((r) => ({
      name: r.display_name,
      latitude: Number(r.lat),
      longitude: Number(r.lon),
      area: areaOf(r.address),
    }));
  }
}
