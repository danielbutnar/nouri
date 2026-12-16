# Design mockups

- `mockup-v1.dc.html`: first clickable mockup (2026-12-16), published privately as an artifact: https://claude.ai/artifact/JkP2vgfuXvAMXCaGGX81bE

## Mockup v2 (2026-12-16)

The first mockup was rated 1/10 by Daniel, so it was rebuilt from scratch in two directions. Each was built by one agent, then clicked through and fixed by a separate reviewer.

- **A · Warm editorial**: https://claude.ai/artifact/Cn2TVCUvhrGjZpGfchK2M7 (files in `v2/A/`)
- **B · Fresh and vivid**: https://claude.ai/artifact/NQD5LwRyC6PrirWqhJzTMs (files in `v2/B/`)

Pictures are drawn SVG illustrations, because the open photo libraries (Wikimedia Commons, Openverse) refused this connection with "too many requests". Daniel prefers real photos.

## Build screenshots

`build-screens/` holds the whole-app walk through the Flutter web build at 390 x 844 (`node tool/web_walk.mjs`, after `flutter build web --release --no-web-resources-cdn`), one PNG per step, and `contact.png` with all of them. The walk taps through the accessibility tree, checks each screen's text and fails on any console error.
