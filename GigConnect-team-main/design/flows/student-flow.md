# Student flow

Source: the final screens in `design/exports/student/` (Direction G "Mint Ink", retired on 4 Dec 2026; the steps below still describe the flow, but the colours and fonts in the exports are not the current design, see `design/figma-links.md`). Screens 01, 02, 02a, 30 and 30b are shared with job posters.

How to read this file:
- Each step names the screen file and the title shown on the screen.
- Button and link labels are quoted exactly as they appear.
- A destination that the screen itself does not show is marked "(inferred from screen)".
- Routing that comes from the decision register, not from a screen, cites the register.
- Chat screens are not included, because chat is out of scope (register §1).
- Names and amounts are the prototype's dummy data.

## Main path

### 1. Welcome (`01-welcome.png`)

- Title shown: none. The logo, then "Gigs that fit your week." and "Short-term and semester jobs, verified and paid in the app."
- **Get started** → step 2 (inferred from screen).
- **I have an account** → Log in, step 19 (inferred from screen).

### 2. How will you use GigConnect? (`02-account-type.png`)

- Two choices:
  - **University student**: "Local or international. Find short-term and semester gigs."
  - **Job poster**: "Hire students for your café, shop, event or home."
- **Continue** with University student → step 4 (inferred from screen). With Job poster → `poster-flow.md`, step 1 (inferred from screen).
- **Need help?** → step 3 (inferred from screen).

### 3. Need help? (`02a-help-sheet.png`)

- Sheet over step 2, explaining both choices. It ends: "You can go back and change your choice before continuing."
- **Got it** or the close button → back to step 2 (inferred from screen).

### 4. Create your account (`03-sign-up-student.png`)

- Progress bar: the first of three segments is filled.
- Fields:
  - Full name
  - University (drop-down)
  - University email
  - Phone
  - Password ("At least 8 characters")
- Checkboxes:
  - "I'm an international student." This choice decides whether step 6 is shown (see step 5).
  - "I agree to the terms and privacy policy."
- **Create account** → step 5 (inferred from screen).

### 5. Verify your student status (`04-student-verification.png`)

- Progress bar: two of three segments filled.
- Rows:
  - **Student ID card**: Uploaded.
  - **Selfie**: "We are checking this", with the chip "Pending review".
- Info card: "We check your student status before you can apply."
- **Submit for verification**:
  - International students ("I'm an international student." ticked on step 4) → step 6 (register FR-05, BR-01).
  - Local students skip step 6 → step 7 (register BR-01; confirmed by Abdullah, 16 Nov 2026).
- If verification fails → Verification result, step 21 (inferred from screen).

### 6. Your status (`05-international-student-status.png`)

- International-student path only (register FR-05: the University International Office confirms compliance; BR-01: an international student also needs the compliance case approved before applying). Local students never see this screen.
- Status list:
  - **Documents uploaded**: Done.
  - **University verification**: Done.
  - **Compliance review**: In review.
  - **Approval status**: Pending.
- Text: "Your university's international office confirms eligibility. We only show your status here."
- **Go to home** → step 7 (inferred from screen).

### 7. Home: "Hi, Aisyah" (`06-home.png`)

- Header:
  - "12 new gigs near SS15 Subang".
  - Bell button.
  - Money card: "Earned this month RM 1,248.50", with "6 gigs done · RM 320 pending".
- Search field ("Search café, tutor, usher…") and a filter button.
- Chips: Near me, Weekend, Food and retail.
- **Gigs near you** list, with **See all**.
- Bottom nav: Home (active), Gigs, scan (centre), Wallet, Me.
- Destinations (all inferred from screen):
  - A gig card → step 9.
  - Filter button → Filters, step 22.
  - Bell → Notifications, step 26.
  - Centre scan button → Scan to check in, step 23.

### 8. Map browse (`07-map-browse.png`)

- Title shown: none. A map with gig pins.
- Toggle: Short-term / Long-term. Filter button.
- List sheet: Weekend café crew, Maths tutor Form 4, Event usher.
- How this screen is reached is not shown on any screen.
- A gig → step 9 (inferred from screen). Filter button → step 22 (inferred from screen).

### 9. Gig details (`08-gig-detail.png`)

- Gig: Weekend café crew, Kopi Corner · SS15 Subang.
- Pay: "RM16/hr", "6 hrs · RM96 total", with the badge "SSM verified".
- When "Sat 8am–2pm", Where "2.1 km", Spots "2 of 4".
- **About the gig**.
- **Requirements · You meet all 3**:
  - Student ID verified in GigConnect.
  - Basic Bahasa Melayu and English.
  - Closed-toe shoes.
- Warning card: "Never pay to apply. Report any gig that asks for a deposit. The exact address is shown after you are accepted."
- **Apply now** → step 10 (inferred from screen).
- Report button (warning icon) → Report a problem, step 16 (inferred from screen).
- Bookmark button.

### 10. Apply (`09-apply.png`)

- Gig summary card.
- Toggle "Confirm I'm available". Field "Note to Kopi Corner (optional)".
- Info card: "The employer pays when they accept you. GigConnect holds it until the job is done."
- Caption "Simulated payment (prototype)".
- **Send application** → step 11 (inferred from screen).

### 11. Application sent to Kopi Corner (`10-application-sent.png`)

- Text: "You'll be notified when they respond."
- **View my gigs** → step 12 (inferred from screen).
- **Back to home** → step 7 (inferred from screen).
- If the poster accepts: notification "Application accepted" (step 26). If the poster declines: Application, step 30 (inferred from screen).

### 12. My gigs (`11-my-gigs.png`)

- Tabs: Applied, Upcoming (selected), Completed. Only the Upcoming tab is shown.
- Card: Weekend café crew, with the chip "Accepted" and "RM96 held". Caption "Simulated payment (prototype)".
- Bottom nav: Gigs active.
- The card → step 13 (inferred from screen).
- **Cancel gig** → Cancel gig, step 33 or 34, depending on how soon the gig starts (inferred from screen).

### 13. Gig day (`12-gig-day.png`)

- Ink card: "Scan the QR at Kopi Corner to check in", with **Scan QR**.
- Chip: "Checked in 7:58am".
- Checklist, all ticked: Set up the counter; Serve breakfast orders; Clean tables and close.
- **Proof of completion**: Uploaded.
- Text: "Payment is released when the employer approves your work, or automatically after 48 hours."
- **Scan QR** → step 23 (inferred from screen).
- **Share my shift with a contact** → step 35 (inferred from screen).
- **Submit completion** → step 14, after the poster approves or 48 hours pass (inferred from screen).

### 14. Payment released (`13-payment-released.png`)

- "+RM96.00 released to your wallet", with the caption "Simulated payment (prototype)".
- **Rate Kopi Corner** → step 15 (inferred from screen).
- **View wallet** → step 17 (inferred from screen).

### 15. Rate Kopi Corner (`14-rate-employer.png`)

- Star rating.
- **What went well?** chips: Clear instructions, Paid on time, Friendly team.
- Comment field. Note: "Reviews appear on profiles only after both sides submit."
- **Submit review**: destination not shown.
- **Report a problem** → step 16 (inferred from screen).

### 16. Report a problem (`15-report-a-problem.png`)

- Options:
  - Asked me to pay a deposit (selected)
  - Unsafe conditions
  - Pay or hours different
  - No-show
  - Other
- Details field. "Evidence (optional)": "Tap to upload a photo".
- Notice: "We treat your report as confidential and review it before any action."
- **Submit report**: destination not shown.

### 17. Wallet (`16-wallet.png`)

- Money card:
  - "Available balance RM 948.50".
  - "RM 320.00 releases after check-out".
  - Caption "Simulated payment (prototype)".
  - Buttons: **Withdraw**, **Scan**.
- Earnings chart: Daily / Weekly (selected) / Monthly, "This week RM 826".
- **Recent** list.
- Bottom nav: Wallet active.
- **Withdraw** → step 24 (inferred from screen). **Scan** → step 23 (inferred from screen).

### 18. Profile (`17-profile.png`)

- Header: Aisyah Rahman, Taylor's University, with a verified badge.
- Stats: Rating 4.9, Gigs 23, On time 98%.
- Skills.
- Rows:
  - **Verification** (Student ID)
  - **My applications** (Applied and upcoming)
  - **Reviews**
  - **Log out** ("Sign out of GigConnect")
- Settings button (top right). Bottom nav: Me active.
- Destinations (all inferred from screen):
  - Settings button → step 27.
  - **My applications** → step 12.
  - **Log out** → step 1.

## Other screens and states

### 19. Log in (`30-log-in.png`)

- Text: "Use your university email to continue."
- Fields: University email, Password. Link **Forgot password?**
- **Log in** → step 7 (inferred from screen). Wrong details → step 20 (inferred from screen).
- **New here? Create an account** → step 2 (inferred from screen).
- **Forgot password?**: destination not shown.

### 20. Log in, error (`30b-log-in-error.png`)

- Error card: "Email or password is incorrect. You have 2 attempts left before a 15-minute lock."
- Password field error: "Incorrect password". Link **Reset your password**.
- **Try again**. **New here? Create an account** → step 2 (inferred from screen).

### 21. Verification result (`31-verification-rejected.png`)

- "We couldn't verify your ID": "The photo was blurry, so the expiry date could not be read."
- Checks:
  - **Photo is clear**: Failed.
  - **Name matches**: Passed.
  - **ID is current**: Could not check.
- Info card: "Your account stays unverified. You can browse gigs but cannot apply until you re-upload."
- **Upload a new photo** → step 5 (inferred from screen).
- **Contact support**: destination not shown.

### 22. Filters (`32-filter-sheet.png`)

- Sheet over the Gigs list. **Reset** link.
- Filters:
  - Distance: 1 km, 3 km, 5 km, 10 km.
  - Pay per hour: Any, RM12+, RM15+.
  - Category: Café, Events, Retail, Tutoring.
- Toggle "Verified posters only".
- **Show 14 gigs** → the filtered list (inferred from screen). When nothing matches → step 29 (inferred from screen).

### 23. Scan to check in (`35-scan-qr-check-in.png`)

- Close button and camera frame.
- Text: "Point your camera at the QR code at the venue." Note: "Check-in opens 15 minutes before your shift".
- **Enter code instead**.
- After scanning → step 13, showing "Checked in" (inferred from screen).

### 24. Withdraw (`36-withdraw.png`)

- "Available balance RM 948.50".
- "Amount to withdraw" field. Chips: RM 50, RM 100, RM 150, All.
- Payout account: Maybank ··4021, "1–2 working days". Caption "Simulated payment (prototype)".
- **Withdraw RM 150.00**. If it fails → step 25 (inferred from screen).

### 25. Withdraw, failed (`36b-withdraw-failed.png`)

- Error card: "Withdrawal failed. Maybank ··4021 could not be reached and your balance was not changed."
- **Try again**. **Use another account**.

### 26. Notifications (`37-notifications.png`)

- **Today:**
  - "Application accepted": "Kopi Corner accepted you for Sat 8am–2pm."
  - "Shift tomorrow": "Weekend café crew starts at 8am. Check-in opens 15 minutes before."
- **Earlier:**
  - "RM 96.00 credited".
  - "Verification needs attention": "Your ID photo was too blurry. Upload a new one."
- Destinations of each item: not shown.

### 27. Settings (`38-settings.png`)

- Profile card with **Edit**.
- **Account:**
  - Verification ("Student ID · Verified").
  - Payout account (Maybank ··4021).
- **Preferences:**
  - Notifications ("Gig updates", toggle on).
  - Language (English).
  - Dark mode (Off).
- **Log out** → step 1 (inferred from screen).

### 28. Gigs, offline (`39-offline.png`)

- Error card: "No connection. Showing the last gigs we loaded."
- "You're offline": "Check your Wi-Fi or mobile data. Applying and withdrawing need a connection."
- **Try again**. Bottom nav: Gigs active.

### 29. Gigs, no gigs found (`40-no-gigs-found.png`)

- Search "Barista Cyberjaya", with active filter chips 3 km, RM15+ and Verified.
- "No gigs match your filters": "Try a wider distance or remove the pay filter."
- **Clear filters**. Bottom nav: Gigs active.

### 30. Application, declined (`41-application-declined.png`)

- Gig card with the chip "Declined".
- Info card: "Kopi Corner filled all 4 positions. This does not affect your rating."
- **Similar gigs near you**: Event usher, Barista helper.
- **Browse gigs**.

### 31. Push notifications (`46-push-notifications-student.png`)

- Lock-screen banners:
  - Application accepted
  - Payment released
  - Shift tomorrow
  - Application declined
  - Verification needs attention

### 32. Notifications, enable (`47-enable-notifications.png`)

- "Don't miss a gig update": "Get a message when a poster responds, your payment is released or a shift is about to start."
- Benefits:
  - Application updates
  - Payments
  - Shift reminders
- Text: "You can change this any time in Settings."
- **Turn on notifications**. **Not now**.
- How this screen is reached is not shown on any screen.

### 33. Cancel gig, free (`49-cancel-gig-free.png`)

- Gig card. Info card: "The gig starts in 4 days. You can cancel for free."
- **What happens next**:
  - Poster: Refunded in full.
  - Your reliability score: No change.
  - Your spot: Offered to the next applicant.
- **Why are you cancelling?** Clash with class, Unwell, Other.
- **Keep gig**. **Cancel this gig**.

### 34. Cancel gig, late (`49b-cancel-gig-late.png`)

- Gig card. Warning card: "The gig starts in 2 hours. Cancelling now lowers your reliability score."
- **What happens next**:
  - Poster: Refunded in full.
  - Your reliability score: Will drop.
  - Your spot: Offered to the next applicant.
- Same reasons and buttons as step 33.

### 35. Share my shift (`50-share-my-shift.png`)

- Text: "Let someone you trust know where you are working and when you check in."
- Gig card. "Trusted contact" field.
- Toggles:
  - "Check-in and check-out": "Sent when you scan the QR code" (on).
  - "Reminder to confirm you are safe": "Every 2 hours during the shift" (off).
- Info card: "Your contact sees the venue, the time and your check-in status. They cannot see your wallet or messages."
- **Share my shift**.
