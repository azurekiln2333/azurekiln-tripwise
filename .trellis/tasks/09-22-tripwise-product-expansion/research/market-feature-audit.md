# Travel planner feature audit

Checked on 2026-09-30 against the public product homepages below. The listed
claims come from visible page headings, not inferred from app-store screenshots
or untested paid plans. Tripwise status is based on the current Flutter source
and tests; passing widget tests do not prove every provider feature on a device.

| Product | Publicly advertised capability | Source |
| --- | --- | --- |
| Wanderlog | Itinerary and map together; attraction/restaurant discovery; road trips; reservations; packing and budget | https://wanderlog.com/ |
| TripIt | Automatic itinerary organization from bookings; live flight alerts and travel reminders | https://www.tripit.com/web |
| Polarsteps | Itinerary builder, trip tracking and step updates, trip recap/book, privacy controls and offline use | https://www.polarsteps.com/ |
| Sygic Travel Maps | Day-by-day planning, guides, offline travel maps and trip sharing | https://www.sygic.com/travel |

## Tripwise gap map

| Capability | Current evidence | Next product work |
| --- | --- | --- |
| Map-backed attraction capture | `TripAttractionsTab` opens the real Petal picker as its primary add action. Saved unscheduled attractions have a map detail view, location editing and direct date scheduling. `AppRepository` persists coordinates and POI ID, reuses the same sightseeing POI across trips after confirmation and creates one visit per selected day. Backup/share and widget paths are covered by `trip_attractions_test.dart`. | Verify this new add/detail/schedule path on a signed HarmonyOS device; the current TCP target is offline. |
| Itinerary with map | `DailyRoutePreviewPage`, `PetalMapView` and the route editor show saved stops in order. | Device-check the new attraction add flow and route map together on a signed HarmonyOS build. |
| Reservations, packing, budget and sharing | `Trip.bookings`, packing mutations, `TripFinanceService` and `TripShareService` have local workflows. | Add verified booking import only when an authorized source and parsing contract exist. |
| Automatic booking collection and live flight alerts | No booking-email import or live flight feed is present in the Flutter services. | Define provider and consent contracts, then implement real feeds; never present manual bookings as automatically verified. |
| Tracking and offline map tiles | Local trip records work offline, but no trip GPS track or offline tile package is present. | Design opt-in tracking, retention and offline map licensing/storage before implementation. |
| Cloud collaboration and sync | The expansion task still lists sync queue/conflict review as incomplete. | Finish client sync contract and then integrate the separate server with conflict tests. |

This audit is a feature backlog, not a claim that Tripwise has parity with the
listed products. Prioritize the first row because map selection was the direct
user-reported failure; retain real provider data and manual fallback throughout.
