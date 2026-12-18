// Reference data. Run with `pnpm db:seed` (also runs after `prisma migrate reset`).
// Safe to run again: universities are upserted by name.
import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';

// [VERIFY] Every domain is unconfirmed: check each university's student email domain before
// relying on it. A student email matches a domain or any subdomain of it (sd.taylors.edu.my
// matches taylors.edu.my).
const universities: { name: string; emailDomains: string[] }[] = [
  { name: "Taylor's University", emailDomains: ['taylors.edu.my'] },
  { name: 'Sunway University', emailDomains: ['sunway.edu.my'] },
  { name: 'Monash University Malaysia', emailDomains: ['monash.edu', 'monash.edu.my'] },
  { name: 'Universiti Malaya', emailDomains: ['um.edu.my'] },
  { name: 'Universiti Kebangsaan Malaysia', emailDomains: ['ukm.edu.my', 'ukm.my'] },
  { name: 'Universiti Putra Malaysia', emailDomains: ['upm.edu.my'] },
  { name: 'Universiti Sains Malaysia', emailDomains: ['usm.my'] },
  { name: 'Universiti Teknologi Malaysia', emailDomains: ['utm.my'] },
  { name: 'Asia Pacific University of Technology & Innovation', emailDomains: ['apu.edu.my'] },
  { name: 'UCSI University', emailDomains: ['ucsiuniversity.edu.my'] },
  { name: 'Multimedia University', emailDomains: ['mmu.edu.my'] },
  { name: 'Universiti Tunku Abdul Rahman', emailDomains: ['utar.edu.my'] },
  { name: 'University of Nottingham Malaysia', emailDomains: ['nottingham.edu.my'] },
  { name: 'Xiamen University Malaysia', emailDomains: ['xmu.edu.my'] },
];

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env['DATABASE_URL']! }),
});

// Development stand-ins for each university's international office (FR-05): the one-time
// compliance link goes here, so it lands in Mailpit. [VERIFY] Replace with the real addresses
// (minutes 2026-11-16, action A3); a university with no address sends its cases to an Admin.
// Never in production: there a stand-in would send real students' links to an address that
// does not exist, and the case would wait 14 days instead of going to an Admin at once.
const production = process.env['NODE_ENV'] === 'production';
const devOfficeEmail = (name: string) =>
  production
    ? null
    : `international-office.${name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')}@gigconnect.local`;

for (const u of universities) {
  await prisma.university.upsert({
    where: { name: u.name },
    create: { ...u, internationalOfficeEmail: devOfficeEmail(u.name) },
    update: { emailDomains: u.emailDomains },
  });
  // Fills a missing address only; an address already set is never overwritten.
  if (!production) {
    await prisma.university.updateMany({
      where: { name: u.name, internationalOfficeEmail: null },
      data: { internationalOfficeEmail: devOfficeEmail(u.name) },
    });
  }
}
// The skills students can pick (FR-06). Order is the order shown. Adding a skill here and
// re-seeding is safe; renaming one creates a new skill and leaves the old one in place.
const skills = [
  'Barista',
  'Customer service',
  'Cashier',
  'Food preparation',
  'Waiting tables',
  'Retail sales',
  'Stock and inventory',
  'Event crew',
  'Ushering',
  'Promoter',
  'Photography',
  'Tutoring: Maths',
  'Tutoring: Science',
  'Tutoring: English',
  'Bahasa Melayu',
  'Mandarin',
  'Canva',
  'Microsoft Excel',
  'Social media',
  'Data entry',
  'Delivery',
  'Cleaning',
];
for (const [sortOrder, name] of skills.entries()) {
  await prisma.skill.upsert({ where: { name }, create: { name, sortOrder }, update: { sortOrder } });
}
console.log(`Seeded ${universities.length} universities and ${skills.length} skills.`);
await prisma.$disconnect();
