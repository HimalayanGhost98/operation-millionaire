# Operation Millionaire — V13 development checkpoint

## Current integration boundary
- Draft branch: v13-employee-checkout-draft, originally based on V11.2.0 (864023f).
- V12 must be verified and integrated before this branch is merged or deployed.
- No paid assets or services authorized for this milestone.

## V12.1 employee and customer simulation (draft)
- Existing shopper route now includes browsing, a second waiting customer, and promotion of the waiting shopper to checkout.
- Employee returns to register before timed checkout. Manual checkout remains possible.
- main.gd: record_shop_sale(index) is the shared paid transaction ledger for visible and offscreen retail.
- Indices 0–2 represent city boutiques; 3–4 represent local branches.
- Staffed offscreen stores can sell one item per 24 seconds of active daytime play, subject to stock and existing daily demand. The rendered store is excluded. No offline catch-up.
- shop_day_units and shop_day_revenue are saved; closing subtracts previously paid units from demand and includes paid revenue without crediting it again.
- tests/game.gd adds checks for employee checkout, queue, stock/cash conservation, background sales, visible-store exclusion and closing reconciliation.

## Verification
- Code committed, not runtime-verified. No push workflow was returned for the draft branch.
- Before release, integrate with verified V12, run Godot import and isolated game tests, then test mobile Safari.
- Check actual employee gestures, queue routing, notifications, saved-game migration and day-close totals. Test with multiple stores, price changes and city travel.
- Existing returning-customer bonus remains separate from regular demand.
- The 24-second cadence and daily demand caps are provisional gameplay balance, not real business hours or offline income.

## Next
1. Verify and stabilize V12.1 including actual mobile gameplay.
2. Add explicit staff schedules, restocking tasks and richer checkout animation.
3. V12.2: authentic business-specific catalogs and interiors, using licensed or original images.
4. Continue audio, facial realism, lifestyle and NPC milestones from the V13 brief.
