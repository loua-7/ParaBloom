# Phase B: realism upgrade
Keep the existing flat design and palette (darkPurple 0xFF3B1C4A, violet 0xFF7B3FA0, lavender 0xFFF4EDF9, white, textDark 0xFF2A1633, textLight 0xFF7A6A85, sale 0xFFD64572). No shadows or gradients except on photo overlays for text legibility. No google_fonts package. Avoid deprecated Flutter APIs.

## B1. Market and language (real, not cosmetic)
- One config value MARKET = FR | UK | TN. FR: French, EUR, VAT 20%. UK: English (en-GB), GBP, VAT 20%, UK-style addresses (postcode), delivery free from 30. TN: French, TND ("DT", 3 decimals). Default FR.
- Implement real localisation with Flutter gen-l10n (ARB files for fr, en, ar with RTL support). The language setting must actually switch all texts. Prices and dates use intl formatting. Remove every hard-coded string and the old money() hack.
- Prices are stored VAT-inclusive; show "TTC"/"inc. VAT" and the VAT amount on the order summary.

## B2. Photos and media (most important)
- Every product gets 3 to 4 images. Write a generator script in /tools (Python or Node, reproducible, no external paid service) that creates ORIGINAL high-quality packshots as SVG then PNG/WebP (800x800): tube, jar, pump bottle, dropper serum, shampoo bottle, baby wash, supplement tub, capsule box, all brand-neutral, in the palette, with a label showing the fictional brand and product name. View 1: front packshot on white. View 2: angled or with a texture swatch. View 3: product on a soft lavender lifestyle background. Also generate: category images (Visage, Corps, Cheveux, Bébé, Compléments, Bio, Hygiène), 5 promo banners (1200x500), and fictional brand wordmark logos.
- Use FICTIONAL brand names and products only (no real trademarks, no copied brand imagery). Replace the old real-brand seed data with about 60 realistic products across all categories, 12 fictional brands, realistic French/English descriptions, real INCI-style ingredient lists, usage advice, precautions, sizes with their own prices (e.g. 50 ml / 100 ml / 200 ml, 30 / 60 / 90 capsules), stock levels, a few out of stock, 15 on sale, ratings, and 3 to 8 reviews per popular product.
- If you have internet access you may use photos ONLY from sources with a clear free licence (Unsplash, Pexels, Wikimedia CC0) for lifestyle/banner images, and record each licence in docs/ATTRIBUTIONS.md. Never hot-link random images.
- Backend serves media from /media/** (static folder or configured upload directory, volume-mounted in Docker). Add image tables (product_images, banners, categories, brands) in a Flyway migration.
- Admin panel: multipart image upload for products and banners (validate type and size, generate thumbnails), so I can replace generated images with real photos later.
- Flutter: cached_network_image, shimmer skeletons while loading, fade-in, Hero transition from product card to product page, pinch-to-zoom gallery with page indicator, graceful placeholder on error.

## B3. Home screen like a real retailer
Top bar with logo, search, wishlist, cart; rotating hero banners (admin-managed, tap opens a category or product); image category tiles; "Ventes flash" row with a live countdown timer; "Meilleures ventes"; "Nouveautés"; brand carousel with logos; "Recommandé pour vous" (based on viewed and ordered categories); "Vus récemment"; trust strip (free delivery threshold, secure payment, pharmacist advice, easy returns); newsletter signup block; footer links. Pull-to-refresh everywhere.

## B4. Search and catalogue
Autocomplete suggestions endpoint (products, brands, categories), recent searches, "no results" with suggestions, infinite scroll with server-side pagination, filter chips showing active filters, filter counts, sort, grid/list toggle, brand pages, category pages with banner, "In stock" and "On sale" quick filters.

## B5. Product page like a real one
Gallery, brand link, rating summary with star distribution bars, size/variant selector that changes price, stock, and images, VAT info, delivery estimate ("Livraison estimée le ..."), low-stock message ("Plus que 3 en stock"), accordions (description, how to use, ingredients INCI, precautions), supplement disclaimer ("Ce produit est un complément alimentaire, ne remplace pas une alimentation variée"), pharmacist advice box, verified reviews with sorting, "helpful" votes, review form, "Complétez votre routine" cross-sell, "Achetés ensemble" bundle with a combined add button, share button, wishlist heart, sticky add-to-basket bar. Avoid medical claims.

## B6. Cart, checkout, account (retention features)
- Cart: free-delivery progress bar, save for later, promo code, upsell row, quantity limits from stock, price/stock change warnings when reopening.
- Checkout stays exactly 3 steps (Réception, Paiement, Résumé). Add delivery options (standard, express with a fee, pharmacy pickup with a list of pickup points and opening hours), order notes, and a confirmation screen with animation and order reference. Payment stays simulated and never stores card data.
- Orders: status history with timestamps, tracking timeline, invoice PDF download (backend generated), cancel while RECEIVED (restores stock), "Recommander" in one tap, "Mes essentiels" list with a "Réapprovisionner" button, and reorder reminders to support the loyalty goal.
- Loyalty: points earned per order, a tier badge, points visible in Profile (simple and consistent, redeemable as a promo code).
- Onboarding (3 screens, shown once), real forgot-password flow with a tokenised reset link sent by email (use MailHog in docker-compose for dev), order confirmation and status emails with HTML templates, in-app notifications generated by order status changes plus local notifications on the device.
- Pages: FAQ, contact, CGV, mentions légales, privacy policy, cookies/consent, store/pickup locator list. Account deletion and data export must really work (RGPD/GDPR).

## B7. Backend and admin quality
- Admin panel upgrade: dashboard (sales today/week/month, orders by status, top products, low-stock alerts), product/brand/category/banner management, promo code management, order management with status updates and notes, CSV export. Same purple theme.
- Add pagination, ETag or cache headers for static data, rate limiting on login and register, password rules, input sanitisation, security headers, structured logging, Actuator health, global error handling in the app's language, an audit log of stock changes, springdoc OpenAPI, Dockerfile for the backend, full docker-compose (db, backend, mailhog), .env.example, GitHub Actions CI (backend tests, flutter analyze/test).
- Tests: keep existing, add tests for pricing/VAT/promo/stock restore, pagination, filters, auth rules, admin authorisation, and a widget test for the main flows.

## B8. UX polish
Smooth page transitions, subtle animations (add-to-cart feedback, badge bounce), haptic feedback, empty/error/offline states with retry, accessibility labels, text scaling support, tap targets at least 44 px, safe areas, tablet layout (NavigationRail, multi-column grids, max content width), consistent spacing, no overflow errors on any screen size from 320 px wide to a tablet.

# Method
Order: Phase A, then database migrations and seed, backend, tools/image generator, admin panel, Flutter, docs. After each phase run the full checks listed in Phase A and commit. Keep README.md up to date (install, run, env variables, test accounts, how to switch MARKET, how to replace images).

# Acceptance criteria (verify and report each)
- Clean build and all tests pass for backend and frontend; flutter analyze has no errors; app runs in Chrome against the real backend with the seeded catalogue.
- Every product shows real-looking images everywhere (home, catalogue, product, cart, orders), with working gallery, skeletons and placeholders.
- Switching language and market changes texts, currency, VAT and formatting.
- End-to-end flow works: onboarding, register, search with suggestions, filter, product variants, cart with free-delivery bar, promo, 3-step checkout, confirmation, invoice PDF, order email in MailHog, admin updates status, customer sees the timeline, reorder works.
- Security: users cannot see other users' data, admin routes return 403 for normal users, totals cannot be forged, rate limiting works.
- docs/AUDIT.md, docs/ATTRIBUTIONS.md and README.md exist and are accurate.
Finish with a summary of what was fixed, what was built, how to run it, and anything not done.
