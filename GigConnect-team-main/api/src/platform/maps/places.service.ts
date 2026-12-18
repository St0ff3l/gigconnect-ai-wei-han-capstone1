import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { createHash } from 'node:crypto';
import { Redis } from 'ioredis';
import { apiError } from '../http/api-error.js';
import { REDIS } from '../redis/redis.module.js';
import { MapsProvider, type Place } from './maps-provider.js';

const CACHE_SECONDS = 24 * 60 * 60;
/** One request a second to the provider, across all API instances. */
const PROVIDER_GAP_MS = 1100;
const SEARCHES_PER_USER_PER_MINUTE = 20;

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

/** Address search with the caching and pacing the provider asks for. */
@Injectable()
export class PlacesService {
  private readonly logger = new Logger(PlacesService.name);

  constructor(
    private readonly maps: MapsProvider,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  async search(userId: string, text: string): Promise<Place[]> {
    const query = text.trim().replace(/\s+/g, ' ');
    // v2: results carry the area since browse jobs (D2); v1 entries had none.
    const cacheKey = `maps:search:v2:${createHash('sha256').update(query.toLowerCase()).digest('hex')}`;
    const cached = await this.redis.get(cacheKey);
    if (cached) return JSON.parse(cached) as Place[];

    const userKey = `maps:user:${userId}`;
    if ((await this.redis.incr(userKey)) === 1) await this.redis.expire(userKey, 60);
    if (Number(await this.redis.get(userKey)) > SEARCHES_PER_USER_PER_MINUTE) throw this.busy();

    await this.waitForSlot();
    let places: Place[];
    try {
      places = await this.maps.search(query);
    } catch (e) {
      this.logger.warn(`Address search failed: ${String(e)}`);
      throw apiError(HttpStatus.SERVICE_UNAVAILABLE, 'PLACES_UNAVAILABLE', 'Address search is not working right now. Try again in a moment.');
    }
    await this.redis.set(cacheKey, JSON.stringify(places), 'EX', CACHE_SECONDS);
    return places;
  }

  private async waitForSlot(): Promise<void> {
    for (let attempt = 0; attempt < 6; attempt++) {
      if (await this.redis.set('maps:provider:slot', '1', 'PX', PROVIDER_GAP_MS, 'NX')) return;
      await sleep(400);
    }
    throw this.busy();
  }

  private busy() {
    return apiError(HttpStatus.TOO_MANY_REQUESTS, 'PLACES_BUSY', 'Address search is busy. Try again in a moment.');
  }
}
