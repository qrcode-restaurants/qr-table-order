# Restaurant QR Table Ordering — Planning Doc
Date: 29 Dec 2026
Owner: Wahaj (student, Hyderabad, Pakistan)

## Idea
Har table par QR code. Customer scan kare, menu khule, wahin se order kare.
Restaurant ko order table number ke saath kitchen/counter screen par mil jaye.
Customer ko app download nahi karni. Browser me sab chale.

## Problem
Busy time par waiter kam par jate hain. Order lene me der, galat order,
kitchen tak order pohanchne me time. Customer waiter ko dobara bulata rehta hai.

## Research verdict (ChatGPT + Gemini, 29 Dec 2026)
- Verdict: TEST pehle, full build baad me.
- Pakistan me competitors pehle se hain: MenuJaan (Rs 1,499/mo), Qlinko,
  Raftaar, QRMenu.pk (Rs 4,999-9,999/mo), Cafe QR, MenuBeacon, iSmart Serve,
  AvenzaPOS, TillMate.
- Sirf QR menu se paisay nahi milenge. Faida saaf dikhana hoga:
  order seedha kitchen, kam galti, kam waiter load, extra item sale (upsell).
- Pricing market me monthly hai (Rs 999-4,500 test range).
  Note: Wahaj ki shart subscription nahi thi — pricing model baad me decide hoga.
  Demo/pilot pehle, paisay ka faisla validation ke baad.

## Target customer
Busy cafes, fast-food, chai lounges, medium restaurants (Hyderabad pehle).
Fine dining nahi, jahan log waiter service pasand karte hain.

## MVP (demo version)
1. Table QR: har table ka alag QR, scan par table number auto attach.
2. Mobile menu: categories, item, price, photo (demo data), add/remove, note
   (jaise "less spicy").
3. Cart + order place. Order confirmation customer ko dikhe.
4. Kitchen/counter dashboard: live orders table number + time ke saath,
   Accept / Complete / Reject.
5. Sold-out toggle: item 1 click me hide.
6. Upsell suggestion: burger add ho to "Fries + drink add karein?"
7. Demo data: ek dummy cafe ka menu, 5 tables.
8. Mobile-first, fast load, English + Roman Urdu friendly labels.

## Demo me NAHI banana
Payment, login/signup, mobile app, loyalty points, inventory, multi-branch,
AI chatbot, POS integration.

## Tech (demo)
Single-page web app, demo data browser me hi (localStorage), koi backend nahi.
Baad me real version: backend + database + live updates.

## Validation plan
1. 10 restaurant/cafe owners se baat: peak time problem, order galti,
   waiter load, monthly kitna denge.
2. 3 cafes ko 2 haftay free pilot, 4-5 tables par QR.
3. Measure: QR scans, orders, galtiyan, waiter load, extra sale.
4. Pay-test: pilot ke baad paisay maango. Paisay = asli validation.
   Koi na de to idea rok do.

## Risks
- Customer QR scan na kare (waiter option bhi rakho).
- Slow internet (menu fast load ho).
- Staff naya system na seekhe (dashboard bilkul simple).
- Fake/prank order (counter confirmation).
- Pehle se POS hai (baad me integration socho).

## Next step
Claude se demo website banwana, phir cafes ko dikha kar validation.

## Live demo update (29 Dec 2026 night)
- Live: https://qr-table-order-demo-syedwahaj121s-projects.vercel.app (Vercel project qr-table-order-demo, SSO protection disabled)
- Menu only opens with ?table=1..5 (QR scan); direct open shows "QR scan karein". QR sheet: ~/workspace/qr-tables.png
- Kitchen screen separate link /#kitchen, hidden from customer. WhatsApp order button added (demo number 923001234567 placeholder).
- Orders sync across devices via free restful-api.dev object ff808181a2289a8e01a2c2c7482a0e19, polling 3s. Demo-grade only, not for real pilot data.
- Offline option explained: local WiFi server on restaurant PC/tablet, QR to local IP, no internet needed but PC+WiFi required.
