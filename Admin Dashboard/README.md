# Medaris Admin Dashboard

The React dashboard uses the API for administrator login, announcements, kitabs and
material files, and events. In development, Vite proxies `/api` requests to
`https://medaris-app-aastu.onrender.com`. Set `VITE_API_BASE_URL` to override
that API base URL for local development or another deployment.

## Run locally

1. Configure the API's `DATABASE_URL` and start the API from `api/`.
2. Ensure an active administrator account exists in the database.
3. From this directory, run `npm ci` and `npm run dev`.

Cloudflare R2 credentials are also required for PDF, audio, and poster uploads.
