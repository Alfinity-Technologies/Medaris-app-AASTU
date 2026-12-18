# Medaris App

## Prerequisites

- Node.js 20 or newer
- Flutter SDK matching the Dart constraint in `mobile/pubspec.yaml`
- PostgreSQL running locally with a database matching `DATABASE_URL` in `api/.env`

The API reads `api/.env`. Keep its secrets local. Set `DATABASE_URL`, a strong
`JWT_ACCESS_SECRET`, and `INITIAL_ADMIN_NAME`, `INITIAL_ADMIN_EMAIL`, and
`INITIAL_ADMIN_PASSWORD` (at least 12 characters). Cloudflare R2 settings are
only required for uploading kitab files or event posters.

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
`http://localhost:5000/api/health`.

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

