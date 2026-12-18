import { randomInt } from 'node:crypto';

/**
 * What a student may know of a job's place before acceptance (browse-jobs minutes D2): the
 * district, the distance and an approximate map point, never the exact coordinates or address.
 *
 * Each job gets one approximate point, 200 to 500 m from the exact place in a random direction,
 * set when the place is set and kept until it changes. The distance and the radius search use
 * that point too. Were the distance worked out from the exact place, a student could measure it
 * from three spots and find the place.
 */
export const APPROX_MIN_METRES = 200;
export const APPROX_MAX_METRES = 500;
/** Distances are shown to 0.1 km (browse-jobs minutes D13). */
export const DISTANCE_STEP_KM = 0.1;

const METRES_PER_DEGREE_LAT = 111_320;

export interface Point {
  latitude: number;
  longitude: number;
}

/** `random` returns a number in [0, 1); tests pass their own. */
export function approximatePoint(exact: Point, random: () => number = cryptoRandom): Point {
  const distance = APPROX_MIN_METRES + random() * (APPROX_MAX_METRES - APPROX_MIN_METRES);
  const bearing = random() * 2 * Math.PI;
  const dLat = (distance * Math.cos(bearing)) / METRES_PER_DEGREE_LAT;
  const dLon = (distance * Math.sin(bearing)) / (METRES_PER_DEGREE_LAT * Math.cos((exact.latitude * Math.PI) / 180));
  return { latitude: exact.latitude + dLat, longitude: exact.longitude + dLon };
}

/** Great-circle distance in metres (haversine, mean Earth radius). */
export function metresBetween(a: Point, b: Point): number {
  const r = 6_371_008.8;
  const rad = (d: number) => (d * Math.PI) / 180;
  const h =
    Math.sin(rad(b.latitude - a.latitude) / 2) ** 2 +
    Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(rad(b.longitude - a.longitude) / 2) ** 2;
  return 2 * r * Math.asin(Math.sqrt(h));
}

/** 2_149 m → 2.1 km. */
export function roundedKm(metres: number): number {
  // Whole hundreds of metres, then km: 2_150 / 100 = 21.5 exactly, so 2.2 km, with no float drift.
  return Math.round(metres / (DISTANCE_STEP_KM * 1000)) / 10;
}

function cryptoRandom(): number {
  return randomInt(0, 2 ** 32) / 2 ** 32;
}
