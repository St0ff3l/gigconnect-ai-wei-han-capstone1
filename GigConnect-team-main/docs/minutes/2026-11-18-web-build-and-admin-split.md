# Minutes: web build and the admin dashboard split

- Date and time: 18 Nov 2026, message received 10:44 pm
- Place / platform: WhatsApp message from the group leader to Abdullah
- Chair: none (written messages, not a meeting)
- Minute-taker: Abdullah Alata
- Present: Ahmad Ali A Algarni (by message), Abdullah Alata
- Absent (with or without apology): Ai Wei Han, Mazihang, Justin Valentino (not consulted)

Abdullah asked the group leader whether he is building the mobile app only, or the mobile app and the website. The question was part of Abdullah's update message about pull requests #22 to #25.

## Agenda

1. Mobile only, or mobile and website.
2. Who builds the admin dashboard (ADR-14, FR-24).

## Decisions

| # | Decision | Affects (ID, e.g. BR-05, ADR-02) | Agreed by |
| --- | --- | --- | --- |
| D1 | The mobile app and the website are built together from the one Flutter codebase, at the same time. The group leader's words: "Flutter can give us all by one code we will have mobile and website" and "In the same time". The website is not a separate project, and Abdullah does not need to take over a web build | ADR-13, register §1 (Clients) | Group leader (message) |
| D2 | Proposed by Abdullah, not yet confirmed: Abdullah builds the admin dashboard screens in the web build (the Figma page "Screens: admin"). The group leader builds admin authentication: admin sign-in, the authenticator code, the admin role check on the server (NFR-05), and the seed script for the first super admin | ADR-14, FR-24, NFR-05, `docs/admin-scope.md` | Proposed by Abdullah. Waiting for the group leader |

## Actions

| # | Action | Owner | Due | Status |
| --- | --- | --- | --- | --- |
| A1 | Confirm or change the admin split in D2 | Ahmad Ali A Algarni (group leader) | TBC | Open |
| A2 | Build the admin dashboard screens once D2 is confirmed. Proposed place in the code: `app/lib/features/admin/`, so the two builds do not touch the same files | Abdullah Alata | TBC | Waiting for A1 |
| A3 | Build admin authentication once D2 is confirmed | Ahmad Ali A Algarni | TBC | Waiting for A1 |

## Open questions carried forward

- Does the group leader accept the admin split in D2 and the folder in A2?
- The admin screens do not yet cover some things the Admin needs: a job page, reports on a booking, the selfie and match result on a verification case, and an account page for the Admin. Abdullah will list them for the group leader before the build starts.

## Next meeting

- Date: TBC
- Agenda items: A1.
