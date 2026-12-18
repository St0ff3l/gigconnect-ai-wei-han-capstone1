# Poster flow

Source: the final screens in `design/exports/poster/` (Direction G "Mint Ink", retired on 4 Dec 2026; the steps below still describe the flow, but the colours and fonts in the exports are not the current design, see `design/figma-links.md`). The poster starts on the shared screens 01 Welcome and 02 "How will you use GigConnect?" (see `student-flow.md`, steps 1 to 3) and logs in on the shared screens 30 and 30b (`student-flow.md`, steps 19 and 20).

How to read this file:
- Each step names the screen file and the title shown on the screen.
- Button and link labels are quoted exactly as they appear.
- A destination that the screen itself does not show is marked "(inferred from screen)".
- Chat screens are not included, because chat is out of scope (register §1). The poster bottom nav on several screens still shows a chat tab; it is not part of this flow.
- Names and amounts are the prototype's dummy data.

## Main path

### 1. Create your account (`18-sign-up-poster.png`)

- Reached from step 2 of `student-flow.md` with **Job poster** selected (inferred from screen).
- Fields:
  - Full name
  - Email
  - Phone
  - Business name (optional)
  - Password ("At least 8 characters")
- Checkbox: "I agree to the terms and privacy policy."
- **Create account** → step 2 (inferred from screen).

### 2. Verify your identity (`19-poster-verification.png`)

- Info card: "We verify every poster. Businesses can add an SSM number for an SSM verified badge."
- Rows:
  - **ID card**: Uploaded.
  - **Selfie**: Uploaded.
  - **SSM registration (optional)**: "We are checking this", with the chip "Pending review".
- Field "SSM number (optional)".
- **Submit for verification** → step 3 (inferred from screen).

### 3. Home: "Hi, Farah" (`20-poster-home.png`)

- Header: badge "SSM verified" and a bell button.
- Money card:
  - "Held for open jobs RM 105.60".
  - "1 open job · 3 applicants".
  - Caption "Simulated payment (prototype)".
  - **Post a job**.
- Tiles: Open jobs 1, Applicants 3, Held RM105.60.
- **Your jobs**: Weekend café crew, Kopi Corner · SS15 Subang, RM16/hr, "2 of 4 spots", with the chip "Open" and "3 applicants".
- Bottom nav: Home (active), Applicants, plus (centre), Me.
- Destinations (all inferred from screen):
  - **Post a job** or the centre plus → step 4.
  - The job card → step 7.

### 4. Post a job: basics (`21-post-a-job-basics.png`)

- Progress bar: the first of three segments is filled.
- Field: Job title.
- Category chips: Food and retail, Events, Tutoring, Other.
- Toggle: Short-term / Long-term. Text: "Short-term is one day. Long-term is about 4 months, one semester."
- Field: Description.
- **Next** → step 5 (inferred from screen).

### 5. Post a job: when and where (`22-post-a-job-when-and-where.png`)

- Progress bar: two of three segments filled.
- Fields: Date, Start time, End time, Location. Link **Use my address**.
- Spots stepper (4).
- **Next** → step 6 (inferred from screen).

### 6. Post a job: pay and review (`23-post-a-job-pay-and-review.png`)

- Progress bar: all three segments filled.
- Fields: Pay rate (RM16/hr), Hours (6).
- Totals:
  - Total per worker: RM96.
  - Platform fee (10%): RM9.60.
  - You pay in total: RM105.60.
- Requirement chips: Student ID verified; BM + English; Closed-toe shoes.
- Info card: "You pay RM105.60 when you accept a worker. GigConnect holds it until you approve the work. The worker receives the full RM96." Caption "Simulated payment (prototype)".
- How the platform fee is charged depends on D-01 (`docs/decisions-pending.md`), which is still pending.
- **Post job** → step 3 (inferred from screen). While nobody has applied, Applicants shows step 13 (inferred from screen).

### 7. Applicants (`24-applicants.png`)

- Header: "Weekend café crew · Sat 8am–2pm · 2 of 4 spots filled".
- Tabs: Applied (selected), Accepted.
- Applicants, each with a rating and the badge "Verified":
  - Aisyah Rahman (Taylor's University)
  - Daniel Tan (Sunway University)
  - Nurul Aina (Universiti Malaya)
- Bottom nav: Applicants active.
- An applicant → step 8 (inferred from screen).

### 8. Applicant profile (`25-applicant-profile.png`)

- Title shown: none. Header with Aisyah Rahman, Taylor's University and a verified badge.
- Stats: Rating 4.9, Gigs 23, On time 98%.
- Skills. Badge "Student ID verified".
- "Note from Aisyah".
- Reviews from Sunway Convention and Brew and Co.
- **Accept Aisyah**:
  - → step 9 when payment succeeds (inferred from screen).
  - → Pay Aisyah Rahman, step 14, when payment fails (inferred from screen).
- **Decline**: destination not shown.

### 9. Aisyah Rahman is confirmed (`26-worker-confirmed.png`)

- Text: "RM105.60 held: RM96.00 pay and RM9.60 platform fee". Caption "Simulated payment (prototype)".
- Link **Cancel booking** → Cancel worker, step 17 (inferred from screen).
- **Review completed work** → step 10, once the student submits completion (inferred from screen).
- **Back to home** → step 3 (inferred from screen).

### 10. Review work (`27-approve-and-release.png`)

- Card "Aisyah submitted completion":
  - "Checked in at 7:58am".
  - "Checklist 3 of 3 done".
  - Photo placeholder.
- Card "RM105.60 held": "RM96.00 goes to Aisyah when you approve. RM9.60 is the platform fee. It releases automatically in 48 hours if you do nothing." Caption "Simulated payment (prototype)".
- **Approve and release RM96.00** → step 11 (inferred from screen).
- **Report a problem** → step 15 (inferred from screen).

### 11. Rate Aisyah (`28-rate-worker.png`)

- Star rating.
- **What went well?** chips: On time, Hard-working, Great attitude.
- Comment field. Note: "Reviews appear on profiles only after both sides submit."
- **Submit review**: destination not shown.
- **Report a problem** → step 15 (inferred from screen).

### 12. Profile (`29-poster-profile.png`)

- Header: Kopi Corner, with a verified badge and "SSM verified".
- Stats: Rating 4.8, Jobs posted 12, Paid on time 100%.
- Rows:
  - **Verification** (SSM)
  - **My jobs** (Open and past jobs)
  - **Payment method** (Maybank ··4021)
  - **Reviews**
  - **Log out** ("Sign out of GigConnect")
- Bottom nav: Me active.
- **Log out** → Welcome, `student-flow.md` step 1 (inferred from screen).

## Other screens and states

### 13. Applicants, empty (`42-applicants-empty.png`)

- Job selector: "Weekend café crew · Sat 8am–2pm".
- "No applicants yet": "Your gig is live. We'll notify you when a verified student applies."
- **Edit gig** → step 4 (inferred from screen). Bottom nav: Applicants active.

### 14. Pay Aisyah Rahman (`43-payment-failed.png`)

- Error card: "Payment failed. Your bank did not approve it, and you have not been charged."
- Money card: "Amount due (includes RM 9.60 fee) RM 105.60".
- Rows: Gig (Weekend café crew), Student (Aisyah Rahman), Method (Online banking (FPX)).
- Caption "Simulated payment (prototype)".
- **Try again**. **Change payment method**.

### 15. Report a problem (`44-report-a-problem.png`)

- **What went wrong?**
  - Worker did not show up (selected)
  - Work not completed
  - Unsafe behaviour
  - Wrong person attended
  - Other
- Field "Details (optional)".
- Notice: "Payment is held while we review. We will notify you of the outcome."
- **Submit report**: destination not shown.

### 16. Push notifications (`48-push-notifications-poster.png`)

- Lock-screen banners:
  - New applicant
  - Student checked in
  - Work submitted
  - Payment failed

### 17. Cancel worker (`51-cancel-worker-booking.png`)

- Card: Aisyah Rahman, "Weekend café crew · Sat 8am–2pm".
- Info card: "You get a full refund of RM105.60 to your payment method. Aisyah's reliability score is not affected."
- **What happens next**:
  - Your refund: RM105.60.
  - Platform fee: Refunded.
  - Your spot: Open to new applicants.
- Caption "Simulated payment (prototype)".
- **Keep booking**. **Cancel booking**.
