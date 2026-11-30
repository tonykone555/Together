# Together.
A mobile-first roommate discovery web app for the Costa del Sol.

## Run
Serve the repository root over HTTP (e.g. python -m http.server 8000). Without configuration the app displays clearly labeled fictional profiles. No demo passwords or simulated accounts are accepted.

## Connect a dedicated Supabase project
1. Create a separate project, enable email/password auth and configure email confirmation and allowed redirect URLs for your deployment.
2. Run supabase/setup.sql in its SQL editor once. Review RLS and test with two distinct test accounts before launch.
3. Set supabaseUrl and supabaseKey in config.js to the project URL and publishable key only. Never commit a secret/service-role key.
4. Optionally set googleMapsKey to a browser-restricted Maps JavaScript API key with allowed production origins and quota controls. Otherwise the app uses Leaflet/OpenStreetMap. City-level markers are deliberately approximate.
5. Deploy the static root to a hosting service. Test registration, confirmation, password reset, photo upload, profile visibility, blocking, messaging and logout.

## Current limitations
The Circle is a personal shortlist, not an accepted group membership workflow. Messages load on opening a conversation, not via realtime subscriptions. No production moderation dashboard, rate limits, multilingual UI, account deletion workflow or email delivery configuration is provided yet. Profile removal is not account deletion. Third-party photo URLs are used for onboarding; review image licensing and host approved assets before launch. The app has not been browser or database integration tested. Do not market the prototype as a live community until these checks and production safeguards are complete.
