import { clientBucket } from './rate-limit.js';

describe('clientBucket', () => {
  it('counts an IPv4 address on its own', () => {
    expect(clientBucket('203.0.113.7')).toBe('203.0.113.7');
  });

  it('treats an IPv4 address seen through IPv6 as IPv4', () => {
    expect(clientBucket('::ffff:203.0.113.7')).toBe('203.0.113.7');
    expect(clientBucket('::FFFF:203.0.113.7')).toBe('203.0.113.7');
  });

  it('counts every address in one IPv6 /64 as one client', () => {
    const first = clientBucket('2001:db8:abcd:12::1');
    expect(first).toBe('2001:db8:abcd:12::/64');
    expect(clientBucket('2001:db8:abcd:12:ffff:ffff:ffff:fffe')).toBe(first);
    expect(clientBucket('2001:0db8:abcd:0012:0000:0000:0000:0042')).toBe(first);
    expect(clientBucket('2001:db8:abcd:12::1%eth0')).toBe(first);
  });

  it('keeps different /64 blocks apart', () => {
    expect(clientBucket('2001:db8:abcd:13::1')).not.toBe(clientBucket('2001:db8:abcd:12::1'));
  });

  it('handles the short forms', () => {
    expect(clientBucket('::1')).toBe('0:0:0:0::/64');
    expect(clientBucket('fe80::1')).toBe('fe80:0:0:0::/64');
    expect(clientBucket('64:ff9b::192.0.2.1')).toBe('64:ff9b:0:0::/64');
  });

  it('names a missing address', () => {
    expect(clientBucket(undefined)).toBe('unknown');
  });
});
