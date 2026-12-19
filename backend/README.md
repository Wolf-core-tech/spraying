# Agri-Drone Mission & Operations Management Backend

Node.js + Express backend with **MongoDB Compass** integration for the Agri-Drone Flutter Mobile App.

---

## 1. Quick Setup & MongoDB Compass Connection

### Prerequisites
1. **Node.js** (v18 or higher)
2. **MongoDB Community Server** and **MongoDB Compass** installed on your machine.

---

### Step 1: Open MongoDB Compass
1. Launch **MongoDB Compass** on your computer.
2. In the connection bar, enter:
   ```text
   mongodb://127.0.0.1:27017
   ```
   *(or `mongodb://localhost:27017`)*
3. Click **Connect**.

---

### Step 2: Install Backend Dependencies
In terminal / command prompt:
```bash
cd backend
npm install
```

---

### Step 3: Seed Demo Data into MongoDB Compass
Run the seeder to populate the database matching the exact screens from the app (Rajesh K., Greenfields Farm, Ramesh Patel, October 2025 table with ₹6,27,500 total, 1,255 tanks):
```bash
npm run seed
```

After running this, refresh **MongoDB Compass**. You will see:
- Database: `agridrone_db`
- Collections:
  - `users` (Pilot Rajesh K., Field Officer Amit, Owner Ramanathan)
  - `missions` (Task 1 Morning Shift, Farmers list with geotags & coordinates)
  - `billingrates` (Financial table rows with ₹500/tank rate)

---

### Step 4: Start the API Server
```bash
npm run dev
# or:
npm start
```

The server will start on `http://localhost:5000`.
Test health check in browser:
```text
http://localhost:5000/api/health
```

---

## 2. API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/health` | Backend status & MongoDB check |
| `POST` | `/api/auth/login` | Authenticate / select user role |
| `GET` | `/api/missions?pilotEmail=...` | Get missions assigned to the pilot matching the email |
| `POST` | `/api/missions` | Create new mission ticket (Field Officer) |
| `POST` | `/api/missions/:missionId/farmers/:farmerId/log` | Save task completion metrics or a pending status with its required reason |
| `POST` | `/api/uploads/geotag` | Upload a geotagged PNG photo |
| `POST` | `/api/missions/:missionId/report` | Save completed mission summary addressed to SO, FO, and Admin roles |
| `GET` | `/api/billing/overview?month=October 2025` | Get monthly tanks, revenue & billing table |
| `POST` | `/api/billing/rate` | Update rate per tank (Admin/Owner) |

Uploaded arrival photos are stored by the backend under `backend/uploads/` and served from `/uploads/`. Pilot daily and monthly logs are calculated from the missions returned for the pilot email supplied by the app, including completed acres, tanks used, planned tank count, per-tank rate, and tank-based earnings. Completion reports are saved in the mission's `completionReports` list with recipient roles `sales_officer`, `field_officer`, `owner_admin`, and `admin`, and are included in `GET /api/missions`. This role-targeted backend record is the current delivery mechanism; email and push notifications are not configured.

The pilot email query is a demo scoping mechanism, not authentication. The app does not currently have server-verified login tokens, so production access control must authenticate the caller and authorize mission access on every endpoint.

---

## 3. Running with Flutter App
- If running Flutter on **Android Emulator**, the app connects via `http://10.0.2.2:5000/api`.
- If running on **Windows / Chrome / iOS Simulator**, it connects via `http://localhost:5000/api`.
- You can change and test this URL anytime inside the app under **Profile & Settings** > **MongoDB Compass Backend** > **Test Connection & Sync**.
- Enable **Live Backend** in Profile & Settings to upload arrival photos and submit pilot reports; local demo mode does not transmit mission data.
