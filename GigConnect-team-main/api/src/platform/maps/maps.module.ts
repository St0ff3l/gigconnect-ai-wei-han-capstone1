import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { IdentityModule } from '../../modules/identity/identity.module.js';
import { MapsProvider } from './maps-provider.js';
import { MockMapsProvider } from './mock-maps.provider.js';
import { NominatimMapsProvider } from './nominatim-maps.provider.js';
import { PlacesController } from './places.controller.js';
import { PlacesService } from './places.service.js';

/** MAPS_PROVIDER: "openstreetmap" (leader decision D10) or "mock" (tests and CI, no network). */
function mapsProvider(config: ConfigService): MapsProvider {
  const choice = config.get<string>('MAPS_PROVIDER') || 'mock';
  if (choice === 'mock') return new MockMapsProvider();
  if (choice !== 'openstreetmap') throw new Error(`MAPS_PROVIDER="${choice}" is not one of openstreetmap, mock`);
  // The provider's policy asks each application to say who it is and how to reach it.
  return new NominatimMapsProvider(`GigConnect/0.1 (${config.getOrThrow<string>('MAPS_CONTACT')})`);
}

@Module({
  imports: [IdentityModule],
  controllers: [PlacesController],
  providers: [PlacesService, { provide: MapsProvider, inject: [ConfigService], useFactory: mapsProvider }],
})
export class MapsModule {}
