# Medaris App

## Prerequisites

- Node.js 20 or newer
- Flutter SDK matching the Dart constraint in `mobile/pubspec.yaml`
- PostgreSQL running locally with a database matching `DATABASE_URL` in `api/.env`

The API reads `api/.env`. Keep its secrets local. Set `DATABASE_URL`, a strong
`JWT_ACCESS_SECRET`, and `INITIAL_ADMIN_NAME`, `INITIAL_ADMIN_EMAIL`, and
`INITIAL_ADMIN_PASSWORD` (at least 12 characters). Cloudflare R2 settings are
only required for uploading kitab files or event posters.

## Deploy API and Admin Dashboard on Render

The root `render.yaml` is a Render Blueprint for the API and Admin Dashboard.
The API uses the Neon project linked in `api/.neon`; no database credentials
are stored in the repository. No Render resources are created until you
connect the repository and deploy the Blueprint.

1. Push the repository and `render.yaml` to the GitHub branch you intend to
   deploy. In Render, choose **New > Blueprint**, connect the GitHub repository,
   select that branch, and review the proposed resources.
2. The API and Neon database are in Frankfurt. The API's `DATABASE_URL` is
   prompted for during Blueprint setup; provide the pooled connection string
   for the Neon `production` branch. Keep the string private. The Neon
   production branch now has the app's Prisma schema applied. Render service
   pricing and Neon database pricing are separate; review both before
   deploying.
3. The API uses a small paid Render web-service plan because Render requires a
   paid plan for its pre-deploy migration command. The Admin Dashboard is a
   static site.
4. In the API service's **Environment** settings, add
   `INITIAL_ADMIN_NAME`, `INITIAL_ADMIN_EMAIL`, and `INITIAL_ADMIN_PASSWORD`.
   The password must be at least 12 characters. Also add a generated
   `JWT_ACCESS_SECRET`. Do not put secret values in Git. The deploy command
   runs the idempotent seed and creates the administrator when one does not
   already exist.
5. On each API deploy, Render runs `npm run db:deploy` before starting the
   server. After its first successful deploy, it runs `npm run db:seed` to
   create the initial administrator. The dashboard's `VITE_API_BASE_URL` is
   linked to the deployed API URL.
6. To enable file uploads, add `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`,
   `R2_SECRET_ACCESS_KEY`, and `R2_BUCKET_NAME` to the API service's Render
   environment. These Cloudflare R2 settings are optional for other API
   features. `R2_SIGNED_URL_TTL_SECONDS` defaults to 900.
7. After deployment, verify the API at
   `https://<api-service-host>/health`; verify database connectivity separately
   at `https://<api-service-host>/health/db`. For a Flutter web or mobile
   release, provide the deployed API URL at build time with
   `--dart-define=API_BASE_URL=https://<api-service-host>`.

### Fix Render `package.json` ENOENT

If Render looks for `/opt/render/project/src/package.json`, its API service is
using the repository root instead of the `api` directory. In the API service's
**Settings > Build & Deploy**, set:

- **Root Directory:** `api`
- **Build Command:** `npm ci && npm run db:generate`
- **Pre-Deploy Command:** `npm run db:deploy`
- **Start Command:** `npm start`

Save the settings and redeploy. These are already specified in the root
`render.yaml`; alternatively, commit and push that file, then sync/deploy the
Blueprint so Render applies the configuration. `npm ci` runs `postinstall`
(`prisma generate`), so the Prisma client is generated even if `npm ci` is run
without `DATABASE_URL` set.

## Start the API

Start PostgreSQL first. From the project folder, run these commands in a
terminal:

```powershell
cd api
npm install
npm run db:deploy
npm run db:seed
npm run dev
```

The API listens on `http://localhost:5000`. Verify it at
`http://localhost:5000/health`; database connectivity can be checked at
`http://localhost:5000/health/db`.

## Start the Admin Dashboard

In a second terminal:

```powershell
cd "Admin Dashboard"
npm install
npm run dev
```

Open the Vite URL printed in the terminal, usually `http://localhost:5173`.
Sign in using the initial administrator email and password from `api/.env`.

## Run the Flutter App in Chrome

From a third terminal:

```powershell
cd mobile
flutter pub get
flutter run -d chrome
```

The mobile app uses `http://localhost:5000` for the API when running in Chrome.
If Flutter's Chrome/Edge debug service fails to attach, run Flutter's release
web server instead:

```powershell
flutter run -d web-server --release --web-hostname 127.0.0.1 --web-port 8080
```

Then open `http://localhost:8080`. For an Android emulator, the API default is
`http://10.0.2.2:5000`. For a physical phone, run Flutter with
`--dart-define=API_BASE_URL=http://<computer-lan-ip>:5000` and allow the phone
through your computer's firewall.

