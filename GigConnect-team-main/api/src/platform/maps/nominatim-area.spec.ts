import { areaOf } from './nominatim-maps.provider.js';

describe('areaOf (browse-jobs minutes D2)', () => {
  it('gives the neighbourhood and the town, never the road or house number', () => {
    expect(
      areaOf({ house_number: '7', road: 'Jalan SS 15/4', suburb: 'SS15', city: 'Subang Jaya', state: 'Selangor', postcode: '47500' }),
    ).toBe('SS15, Subang Jaya');
  });

  it('uses what there is', () => {
    expect(areaOf({ road: 'Jalan Ampang', city: 'Kuala Lumpur' })).toBe('Kuala Lumpur');
    expect(areaOf({ suburb: 'Bukit Bintang', city: 'Kuala Lumpur' })).toBe('Bukit Bintang, Kuala Lumpur');
    expect(areaOf({ town: 'Kampar', city_district: 'Kampar' })).toBe('Kampar');
    expect(areaOf({ state: 'Sabah' })).toBe('Sabah');
    expect(areaOf({ road: 'Jalan 1' })).toBeNull();
    expect(areaOf(undefined)).toBeNull();
  });
});
