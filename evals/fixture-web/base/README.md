# Shop admin

The page where shop staff edit a product's description. The text is saved after a pause in
typing, and a dialog inserts references to other products.

- `npm run dev` starts the app.
- `npm run test:unit` runs the vitest tests in `tests/unit/`.
- `npm run test:e2e` builds the app and runs the Playwright tests in `tests/e2e/` in Chromium,
  Firefox and WebKit.

The server in `server/` is a stand-in for the shop's API. It answers like the real one, but keeps
nothing between requests.
