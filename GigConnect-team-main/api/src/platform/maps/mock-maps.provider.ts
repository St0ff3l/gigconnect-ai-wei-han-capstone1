import { MapsProvider, type Place } from './maps-provider.js';

/**
 * For tests and CI (MAPS_PROVIDER="mock"): no network. Any text gives one place in SS15,
 * Subang Jaya, named after the text; "nowhere" gives none.
 */
export class MockMapsProvider extends MapsProvider {
  async search(query: string): Promise<Place[]> {
    if (query.toLowerCase().includes('nowhere')) return [];
    return [{ name: `${query}, SS15, Subang Jaya, Selangor`, latitude: 3.0757, longitude: 101.5864, area: 'SS15, Subang Jaya' }];
  }
}
