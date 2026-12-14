# UniVerse UI features

“Implemented” below means interactive in this Android/iOS Flutter starter,
not available in the production app. See [CONTEXT.md](CONTEXT.md) for the dated log.

## Implemented in the mobile starter

| Feature | What works |
| --- | --- |
| Mobile app targets | Android and iOS hosts, with the UniVerse app name and a custom launcher icon. No web target. |
| Fresh Emerald UI | Shared card, banner, button and responsive page layouts built from Flutter widgets. |
| Sample campus sign-in | Email format validation, code entry, invalid code, change email and simulated resend. The displayed code works locally only. |
| Community home | Opens first after sample sign-in. The feed is a labeled placeholder; posting is not active. |
| Button navigation | Community, Explore, Create, Messages and Profile tabs, plus drill-down routes and Back buttons. |
| Cab Pool | Browse one sample campus-to-airport ride and open its details. |
| Seat request | Review and send a one-seat request, withdraw it, or retry after a decline. Pending does not hold a seat. |
| Organizer review | Switch to an explicitly labeled demo role, approve or decline the request. Only approval reduces the open seat count. |
| Ride chat | After approval, open ride chat and add a local message. Available from ride details and Messages. |
| Reset | Sign out of the preview and clear its local ride state and messages. |

## Designs only or deferred

- Full Cab Pool publishing, ride filters, My Rides, multiple riders, full/cancelled states and notifications.
- Community feed, anonymous rooms, platform search, real Messages/Profile, Buy & Sell, Lost & Found, announcements, events, event photo admin and study resources.
- Production OTP, profile and campus eligibility, app/backend integration, persistent data, real chat, payments and deployment are outside this branch.
