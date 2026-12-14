# UniVerse mobile UI features

Interactive on local preview data. This repository is the separate Android/iOS
Flutter frontend, not the original UniVerse application or its backend.

| Area | What you can try |
| --- | --- |
| Sign-in | Campus-email entry, invalid input/code, simulated resend, change email, and successful demo code routing directly to Community. |
| Community | Compose a post, like, reply, bookmark, copy text to share, and report. |
| Anonymous Rooms | Join campus group rooms with room-specific aliases and local messages; no anonymous DMs. |
| Explore and navigation | Six Explore modules, a Community entry to Rooms, and tabs for Community, Explore, Create, Messages, and Profile. |
| Buy & Sell | Responsive classifieds grid, search and category filters, saved items, seller listing forms, drafts, edit, mark sold, and listing-linked private chat. No buy button, checkout, orders or payments. |
| Lost & Found | Lost/found reports and search, submit private claims or tips, finder-only demo claim review, approved pickup chat, and confirmed return. |
| Announcements | Browse, filter, save, and preview details. Demo admins can publish and edit their own notices. |
| Events | Browse upcoming and past events, confirm a free spot, join a waitlist, accept a simulated offer, cancel a place, and view My Events. Demo admins can create, edit and cancel events. |
| Event photos | Admin-mode image selection from the mobile photo library, preview, and removal. Students can view the local gallery. Images are not uploaded, synced, or retained after reset/restart. |
| Study Resources | Filter by program, semester, subject and resource type; browse sample notes, slides and PYQs, view sample details, and bookmark. No live PDFs or offline downloads. |
| Cab Pool | Destination search and empty state, organizer ride form, My Rides, cancel own ride, and a sample airport flow with withdrawal, organizer approve/decline and confirmed-rider chat. Pending requests never hold seats. |
| Cross-app | Global search, local notification inbox/read state and badge toggle, private demo message inbox, profile editing, reset and sign-out. |

## Not part of this frontend

- Real OTP/campus eligibility, account permissions and mod tooling, server sync,
  photo uploads, push notifications, persistent chat and messages, and online files.
- Full Figma state parity: advanced Cab Pool multi-rider capacity, attendee check-in,
  PDF download, moderation dashboards, and study-resource submission workflows.
- Store deployment, installable release builds, and physical-device validation.
