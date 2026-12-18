import { emailMatchesDomains } from './email-domain.js';

describe('emailMatchesDomains', () => {
  const taylors = ['taylors.edu.my'];

  it.each([
    ['aisyah@taylors.edu.my', true],
    ['aisyah@sd.taylors.edu.my', true],
    ['AISYAH@SD.TAYLORS.EDU.MY', true],
    ['aisyah@evil-taylors.edu.my', false],
    ['aisyah@taylors.edu.my.evil.com', false],
    ['aisyah@gmail.com', false],
    ['not-an-email', false],
  ])('%s → %s', (email, expected) => {
    expect(emailMatchesDomains(email, taylors)).toBe(expected);
  });

  it('matches any of several domains', () => {
    expect(emailMatchesDomains('a@student.monash.edu', ['monash.edu', 'monash.edu.my'])).toBe(true);
  });
});
