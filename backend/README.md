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
| `GET` | `/api/missions` | Get all assigned drone missions |
| `POST` | `/api/missions` | Create new mission ticket (Field Officer) |
| `POST` | `/api/missions/:missionId/farmers/:farmerId/log` | Submit geotagged spray log & photos |
| `GET` | `/api/billing/overview?month=October 2025` | Get monthly tanks, revenue & billing table |
| `POST` | `/api/billing/rate` | Update rate per tank (Admin/Owner) |

---

## 3. Running with Flutter App
- If running Flutter on **Android Emulator**, the app connects via `http://10.0.2.2:5000/api`.
- If running on **Windows / Chrome / iOS Simulator**, it connects via `http://localhost:5000/api`.
- You can change and test this URL anytime inside the app under **Profile & Settings** > **MongoDB Compass Backend** > **Test Connection & Sync**.
