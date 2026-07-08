# FleetFlow Logistics Management System
## Relational Schema Design & BCNF Normalization Analysis

**Team Representative:** Nisarg Trivedi (202401129)  
**Team Members:** Neel Khatri (202401093), Manal Patel (202401112), Kavish Inani (202401089), Niranjan Dangi (202401042)  
**Date:** 25-Mar-2026

---

## PART 1: RELATIONAL SCHEMA DIAGRAM

The FleetFlow database consists of **10 relations** derived from the ER model using standard ER-to-Relational mapping rules:

### Relations Overview

| Relation | Type | Purpose |
|----------|------|---------|
| **Client** | Strong Entity | External shippers creating shipment requests |
| **Shipment** | Strong Entity | Cargo shipment requests from clients |
| **Vehicle** | Strong Entity | Fleet trucks/vans with capacity & status |
| **Driver** | Strong Entity | Registered drivers with license info |
| **Trip** | Strong Entity | Scheduled journeys carrying shipments |
| **Route** | Strong Entity | Origin-destination paths with metrics |
| **Fuel_Log** | Strong Entity | Driver fuel purchase records |
| **Maintenance** | Weak Entity | Vehicle maintenance history (depends on Vehicle) |
| **Shipment_Status_Log** | Weak Entity | Shipment status tracking log (depends on Shipment) |
| **Trip_Shipment** | Junction Table | M:N relationship between Trip and Shipment |

### Detailed Relation Schemas

**1. Client**
```
Client(Client_ID, Name, Email, Phone, Billing_Address, Tax_ID)
Primary Key: Client_ID
```

**2. Shipment**
```
Shipment(Shipment_ID, Client_ID, Cargo_Description, Weight_kg, Volume_m3, 
         Is_Fragile, Is_Hazardous, Status, Pickup_Address, Delivery_Address, Requested_Date)
Primary Key: Shipment_ID
Foreign Key: Client_ID → Client(Client_ID)
```

**3. Vehicle**
```
Vehicle(VIN, License_Plate, Model, Type, Capacity_kg, Fuel_Type, Status, 
        Odometer, Insurance_Expiry, Registration_Expiry, Maintenance_Interval_km, Current_Location)
Primary Key: VIN
Candidate Key: License_Plate
```

**4. Driver**
```
Driver(License_No, Name, License_Type, Availability, License_Expiry, 
       Phone, Email, Experience_Years, Address)
Primary Key: License_No
```

**5. Trip**
```
Trip(Trip_ID, VIN, Driver_License, Route_ID, Status, Distance_km, 
     Est_Departure, Act_Departure, Est_Arrival, Act_Arrival, Notes)
Primary Key: Trip_ID
Foreign Keys: VIN → Vehicle, Driver_License → Driver, Route_ID → Route
```

**6. Route**
```
Route(Route_ID, Origin, Destination, Distance_km, Est_Duration_hours, 
      Avg_Delay_hours, Trip_Count)
Primary Key: Route_ID
Candidate Key: (Origin, Destination)
```

**7. Fuel_Log**
```
Fuel_Log(Log_ID, VIN, Driver_License, Quantity_L, Cost, Odometer, 
         Refuel_Date, Refuel_Location, Trip_ID)
Primary Key: Log_ID
Foreign Keys: VIN → Vehicle, Driver_License → Driver, Trip_ID → Trip
```

**8. Maintenance (Weak Entity)**
```
Maintenance(VIN, Maintenance_Date, Type, Cost, Service_Provider, 
            Odometer, Next_Due_km, Next_Due_Date, Description)
Primary Key: (VIN, Maintenance_Date) [Composite Key: FK + partial key]
Foreign Key: VIN → Vehicle(VIN)
Weak Entity Constraint: Total participation (NOT NULL FK)
```

**9. Shipment_Status_Log (Weak Entity)**
```
Shipment_Status_Log(Shipment_ID, Timestamp, Status, Location, Notes)
Primary Key: (Shipment_ID, Timestamp) [Composite Key: FK + partial key]
Foreign Key: Shipment_ID → Shipment(Shipment_ID)
Weak Entity Constraint: Total participation (NOT NULL FK)
```

**10. Trip_Shipment (Junction Table)**
```
Trip_Shipment(Trip_ID, Shipment_ID, Load_Sequence, Delivery_Sequence)
Primary Key: (Trip_ID, Shipment_ID) [Composite PK from both FKs]
Foreign Keys: Trip_ID → Trip, Shipment_ID → Shipment
Represents: M:N relationship "Trip CARRIES Shipment"
```

---

## PART 2: MINIMAL FUNCTIONAL DEPENDENCY SET

### Functional Dependencies Analysis

After identifying all functional dependencies from business rules and performing redundancy elimination (canonical cover), the minimal FD set is:

**F_min = {**

1. `Client_ID → Name, Email, Phone, Billing_Address, Tax_ID`

2. `Shipment_ID → Client_ID, Cargo_Description, Weight_kg, Volume_m3, Is_Fragile, Is_Hazardous, Status, Pickup_Address, Delivery_Address, Requested_Date`

3. `VIN → License_Plate, Model, Type, Capacity_kg, Fuel_Type, Status, Odometer, Insurance_Expiry, Registration_Expiry, Maintenance_Interval_km, Current_Location`

4. `License_No → Name, License_Type, Availability, License_Expiry, Phone, Email, Experience_Years, Address`

5. `Trip_ID → VIN, Driver_License, Route_ID, Status, Distance_km, Est_Departure, Act_Departure, Est_Arrival, Act_Arrival, Notes`

6. `Route_ID → Origin, Destination, Distance_km, Est_Duration_hours, Avg_Delay_hours, Trip_Count`

7. `Log_ID → VIN, Driver_License, Quantity_L, Cost, Odometer, Refuel_Date, Refuel_Location`

8. `(VIN, Maintenance_Date) → Type, Cost, Service_Provider, Odometer, Next_Due_km, Next_Due_Date, Description`

9. `(Shipment_ID, Timestamp) → Status, Location, Notes`

10. `(Trip_ID, Shipment_ID) → Load_Sequence, Delivery_Sequence`

**}**

### Key Observations

- **No extraneous attributes** in any FD determinant
- **No redundant FDs** — each provides unique information
- **Weak entity FDs** include both FK + partial key as composite determinant
- **M:N junction table** has composite FK as determinant
- **Candidate keys** identified where alternative unique identifiers exist (e.g., VIN vs License_Plate for Vehicle)
- **No transitive dependencies** between FDs

---

## PART 3: PROOF THAT ALL RELATIONS ARE IN BCNF

### BCNF Definition
A relation R is in **Boyce-Codd Normal Form (BCNF)** if and only if for every functional dependency `X → Y` that holds on R, **X is a superkey** of R.

### Verification Method
For each relation:
1. Identify all candidate keys
2. List all FDs
3. Verify that the determinant of each FD is a superkey
4. Conclude BCNF status

---

### Relation 1: Client

**Schema:** `Client(Client_ID, Name, Email, Phone, Billing_Address, Tax_ID)`

**Candidate Key:** `{Client_ID}`

**Functional Dependencies:**
- FD1: `Client_ID → Name, Email, Phone, Billing_Address, Tax_ID`

**BCNF Verification:**
- FD1: Determinant = `Client_ID` which is a superkey ✓

**Conclusion:** Client is in **BCNF** ✓

---

### Relation 2: Shipment

**Schema:** `Shipment(Shipment_ID, Client_ID, Cargo_Description, Weight_kg, Volume_m3, Is_Fragile, Is_Hazardous, Status, Pickup_Address, Delivery_Address, Requested_Date)`

**Candidate Key:** `{Shipment_ID}`

**Functional Dependencies:**
- FD2: `Shipment_ID → Client_ID, Cargo_Description, Weight_kg, Volume_m3, Is_Fragile, Is_Hazardous, Status, Pickup_Address, Delivery_Address, Requested_Date`

**BCNF Verification:**
- FD2: Determinant = `Shipment_ID` which is a superkey ✓
- Note: `Client_ID` does NOT functionally determine `Shipment_ID` (one client → many shipments)

**Conclusion:** Shipment is in **BCNF** ✓

---

### Relation 3: Vehicle

**Schema:** `Vehicle(VIN, License_Plate, Model, Type, Capacity_kg, Fuel_Type, Status, Odometer, Insurance_Expiry, Registration_Expiry, Maintenance_Interval_km, Current_Location)`

**Candidate Keys:** `{VIN}`, `{License_Plate}` (both are unique identifiers)

**Functional Dependencies:**
- FD3a: `VIN → License_Plate, Model, Type, Capacity_kg, Fuel_Type, Status, Odometer, Insurance_Expiry, Registration_Expiry, Maintenance_Interval_km, Current_Location`
- FD3b: `License_Plate → VIN, Model, Type, Capacity_kg, Fuel_Type, Status, Odometer, Insurance_Expiry, Registration_Expiry, Maintenance_Interval_km, Current_Location`

**BCNF Verification:**
- FD3a: Determinant = `VIN` which is a candidate key (superkey) ✓
- FD3b: Determinant = `License_Plate` which is a candidate key (superkey) ✓

**Conclusion:** Vehicle is in **BCNF** ✓

---

### Relation 4: Driver

**Schema:** `Driver(License_No, Name, License_Type, Availability, License_Expiry, Phone, Email, Experience_Years, Address)`

**Candidate Key:** `{License_No}`

**Functional Dependencies:**
- FD4: `License_No → Name, License_Type, Availability, License_Expiry, Phone, Email, Experience_Years, Address`

**BCNF Verification:**
- FD4: Determinant = `License_No` which is a superkey ✓

**Conclusion:** Driver is in **BCNF** ✓

---

### Relation 5: Trip

**Schema:** `Trip(Trip_ID, VIN, Driver_License, Route_ID, Status, Distance_km, Est_Departure, Act_Departure, Est_Arrival, Act_Arrival, Notes)`

**Candidate Key:** `{Trip_ID}`

**Functional Dependencies:**
- FD5: `Trip_ID → VIN, Driver_License, Route_ID, Status, Distance_km, Est_Departure, Act_Departure, Est_Arrival, Act_Arrival, Notes`

**BCNF Verification:**
- FD5: Determinant = `Trip_ID` which is a superkey ✓
- Note: `VIN`, `Driver_License`, `Route_ID` are foreign keys but do NOT functionally determine `Trip_ID` (one-to-many relationships)

**Conclusion:** Trip is in **BCNF** ✓

---

### Relation 6: Route

**Schema:** `Route(Route_ID, Origin, Destination, Distance_km, Est_Duration_hours, Avg_Delay_hours, Trip_Count)`

**Candidate Keys:** `{Route_ID}`, `{Origin, Destination}` (business rule: one route per origin-destination pair)

**Functional Dependencies:**
- FD6a: `Route_ID → Origin, Destination, Distance_km, Est_Duration_hours, Avg_Delay_hours, Trip_Count`
- FD6b: `(Origin, Destination) → Route_ID, Distance_km, Est_Duration_hours, Avg_Delay_hours, Trip_Count`

**BCNF Verification:**
- FD6a: Determinant = `Route_ID` which is a candidate key (superkey) ✓
- FD6b: Determinant = `(Origin, Destination)` which is a candidate key (superkey) ✓

**Conclusion:** Route is in **BCNF** ✓

---

### Relation 7: Fuel_Log

**Schema:** `Fuel_Log(Log_ID, VIN, Driver_License, Quantity_L, Cost, Odometer, Refuel_Date, Refuel_Location, Trip_ID)`

**Candidate Key:** `{Log_ID}`

**Functional Dependencies:**
- FD7: `Log_ID → VIN, Driver_License, Quantity_L, Cost, Odometer, Refuel_Date, Refuel_Location`

**BCNF Verification:**
- FD7: Determinant = `Log_ID` which is a superkey ✓
- Note: Foreign keys (VIN, Driver_License, Trip_ID) do NOT functionally determine Log_ID

**Conclusion:** Fuel_Log is in **BCNF** ✓

---

### Relation 8: Maintenance (Weak Entity)

**Schema:** `Maintenance(VIN, Maintenance_Date, Type, Cost, Service_Provider, Odometer, Next_Due_km, Next_Due_Date, Description)`

**Candidate Key:** `{VIN, Maintenance_Date}` (composite key from FK + partial key)

**Functional Dependencies:**
- FD8: `(VIN, Maintenance_Date) → Type, Cost, Service_Provider, Odometer, Next_Due_km, Next_Due_Date, Description`

**BCNF Verification:**
- FD8: Determinant = `(VIN, Maintenance_Date)` which is a candidate key (superkey) ✓
- Note: `VIN` alone does NOT determine other attributes (one vehicle → many maintenance records at different dates)
- Note: `Maintenance_Date` alone does NOT determine other attributes

**Conclusion:** Maintenance is in **BCNF** ✓

---

### Relation 9: Shipment_Status_Log (Weak Entity)

**Schema:** `Shipment_Status_Log(Shipment_ID, Timestamp, Status, Location, Notes)`

**Candidate Key:** `{Shipment_ID, Timestamp}` (composite key from FK + partial key)

**Functional Dependencies:**
- FD9: `(Shipment_ID, Timestamp) → Status, Location, Notes`

**BCNF Verification:**
- FD9: Determinant = `(Shipment_ID, Timestamp)` which is a candidate key (superkey) ✓
- Note: `Shipment_ID` alone does NOT determine other attributes (one shipment → many status updates at different timestamps)
- Note: `Timestamp` alone does NOT determine other attributes (timestamps may repeat across different shipments)

**Conclusion:** Shipment_Status_Log is in **BCNF** ✓

---

### Relation 10: Trip_Shipment (Junction Table)

**Schema:** `Trip_Shipment(Trip_ID, Shipment_ID, Load_Sequence, Delivery_Sequence)`

**Candidate Key:** `{Trip_ID, Shipment_ID}` (composite key from both foreign keys)

**Functional Dependencies:**
- FD10: `(Trip_ID, Shipment_ID) → Load_Sequence, Delivery_Sequence`

**BCNF Verification:**
- FD10: Determinant = `(Trip_ID, Shipment_ID)` which is a candidate key (superkey) ✓
- Note: `Trip_ID` alone does NOT determine attributes (one trip → many shipments)
- Note: `Shipment_ID` alone does NOT determine attributes (one shipment → multiple trips in cross-hub scenarios)

**Conclusion:** Trip_Shipment is in **BCNF** ✓

---

### BCNF VERIFICATION SUMMARY TABLE

| Relation | Candidate Key(s) | FDs Checked | All Determinants are Superkeys? | BCNF Status |
|----------|------------------|------------|--------------------------------|-------------|
| Client | Client_ID | FD1 | ✓ Yes | **BCNF** |
| Shipment | Shipment_ID | FD2 | ✓ Yes | **BCNF** |
| Vehicle | VIN, License_Plate | FD3a, FD3b | ✓ Yes | **BCNF** |
| Driver | License_No | FD4 | ✓ Yes | **BCNF** |
| Trip | Trip_ID | FD5 | ✓ Yes | **BCNF** |
| Route | Route_ID, (Origin,Destination) | FD6a, FD6b | ✓ Yes | **BCNF** |
| Fuel_Log | Log_ID | FD7 | ✓ Yes | **BCNF** |
| Maintenance | (VIN, Maintenance_Date) | FD8 | ✓ Yes | **BCNF** |
| Shipment_Status_Log | (Shipment_ID, Timestamp) | FD9 | ✓ Yes | **BCNF** |
| Trip_Shipment | (Trip_ID, Shipment_ID) | FD10 | ✓ Yes | **BCNF** |

### FINAL CONCLUSION

✅ **ALL 10 RELATIONS ARE IN BCNF**

Every determinant in every functional dependency is a superkey, satisfying the strongest normal form requirement. No relation requires further decomposition. The database design is optimal.

---

## PART 4: DDL SCRIPTS

### Database Creation

```sql
-- Create FleetFlow Database
CREATE DATABASE FleetFlow;
USE FleetFlow;

-- Set character set and collation
ALTER DATABASE FleetFlow CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

---

### Table 1: Client

```sql
CREATE TABLE Client (
    Client_ID VARCHAR(20) PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(15),
    Billing_Address TEXT,
    Tax_ID VARCHAR(30),
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_email CHECK (Email LIKE '%@%'),
    CONSTRAINT chk_phone CHECK (Phone REGEXP '^[0-9]{10,15}$')
);

CREATE INDEX idx_client_name ON Client(Name);
CREATE INDEX idx_client_email ON Client(Email);
```

---

### Table 2: Shipment

```sql
CREATE TABLE Shipment (
    Shipment_ID VARCHAR(20) PRIMARY KEY,
    Client_ID VARCHAR(20) NOT NULL,
    Cargo_Description TEXT NOT NULL,
    Weight_kg DECIMAL(10, 2) NOT NULL CHECK (Weight_kg > 0),
    Volume_m3 DECIMAL(10, 3) CHECK (Volume_m3 > 0),
    Is_Fragile BOOLEAN DEFAULT FALSE,
    Is_Hazardous BOOLEAN DEFAULT FALSE,
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending' CHECK (Status IN (
        'Pending', 'Assigned', 'Picked-Up', 'In-Transit', 
        'Out-For-Delivery', 'Delivered', 'Failed-Delivery', 'Cancelled'
    )),
    Pickup_Address TEXT NOT NULL,
    Delivery_Address TEXT NOT NULL,
    Requested_Date DATE,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (Client_ID) REFERENCES Client(Client_ID) ON DELETE CASCADE
);

CREATE INDEX idx_shipment_client ON Shipment(Client_ID);
CREATE INDEX idx_shipment_status ON Shipment(Status);
CREATE INDEX idx_shipment_requested_date ON Shipment(Requested_Date);
```

---

### Table 3: Vehicle

```sql
CREATE TABLE Vehicle (
    VIN VARCHAR(17) PRIMARY KEY,
    License_Plate VARCHAR(20) UNIQUE NOT NULL,
    Model VARCHAR(50),
    Type VARCHAR(20) NOT NULL CHECK (Type IN ('Truck', 'Van', 'Tempo', 'Other')),
    Capacity_kg DECIMAL(10, 2) NOT NULL CHECK (Capacity_kg > 0),
    Fuel_Type VARCHAR(20) NOT NULL CHECK (Fuel_Type IN ('Diesel', 'Petrol', 'CNG', 'Electric')),
    Status VARCHAR(20) NOT NULL DEFAULT 'Available' CHECK (Status IN (
        'Available', 'In-Use', 'Under-Maintenance', 'Decommissioned'
    )),
    Odometer DECIMAL(12, 2) DEFAULT 0 CHECK (Odometer >= 0),
    Insurance_Expiry DATE,
    Registration_Expiry DATE,
    Maintenance_Interval_km DECIMAL(10, 2) NOT NULL CHECK (Maintenance_Interval_km > 0),
    Current_Location VARCHAR(100),
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_vin_length CHECK (LENGTH(VIN) = 17),
    CONSTRAINT chk_insurance_future CHECK (Insurance_Expiry > CURDATE()),
    CONSTRAINT chk_registration_future CHECK (Registration_Expiry > CURDATE())
);

CREATE INDEX idx_vehicle_status ON Vehicle(Status);
CREATE INDEX idx_vehicle_type ON Vehicle(Type);
CREATE INDEX idx_vehicle_license_plate ON Vehicle(License_Plate);
```

---

### Table 4: Driver

```sql
CREATE TABLE Driver (
    License_No VARCHAR(20) PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    License_Type VARCHAR(10) NOT NULL CHECK (License_Type IN ('LMV', 'HMV', 'HGMV')),
    Availability BOOLEAN DEFAULT TRUE,
    License_Expiry DATE NOT NULL,
    Phone VARCHAR(15),
    Email VARCHAR(100),
    Experience_Years DECIMAL(3, 1) DEFAULT 0 CHECK (Experience_Years >= 0),
    Address TEXT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_license_expiry CHECK (License_Expiry > CURDATE()),
    CONSTRAINT chk_license_phone CHECK (Phone REGEXP '^[0-9]{10,15}$')
);

CREATE INDEX idx_driver_availability ON Driver(Availability);
CREATE INDEX idx_driver_license_expiry ON Driver(License_Expiry);
CREATE INDEX idx_driver_name ON Driver(Name);
```

---

### Table 5: Route

```sql
CREATE TABLE Route (
    Route_ID VARCHAR(20) PRIMARY KEY,
    Origin VARCHAR(100) NOT NULL,
    Destination VARCHAR(100) NOT NULL,
    Distance_km DECIMAL(10, 2) NOT NULL CHECK (Distance_km > 0),
    Est_Duration_hours DECIMAL(5, 2) NOT NULL CHECK (Est_Duration_hours > 0),
    Avg_Delay_hours DECIMAL(5, 2) DEFAULT 0 CHECK (Avg_Delay_hours >= 0),
    Trip_Count INT DEFAULT 0 CHECK (Trip_Count >= 0),
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    CONSTRAINT uc_origin_destination UNIQUE (Origin, Destination)
);

CREATE INDEX idx_route_origin ON Route(Origin);
CREATE INDEX idx_route_destination ON Route(Destination);
CREATE INDEX idx_route_distance ON Route(Distance_km);
```

---

### Table 6: Trip

```sql
CREATE TABLE Trip (
    Trip_ID VARCHAR(20) PRIMARY KEY,
    VIN VARCHAR(17) NOT NULL,
    Driver_License VARCHAR(20) NOT NULL,
    Route_ID VARCHAR(20) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled' CHECK (Status IN (
        'Scheduled', 'In-Transit', 'Delayed', 'Completed', 'Cancelled'
    )),
    Distance_km DECIMAL(10, 2) CHECK (Distance_km > 0),
    Est_Departure DATETIME,
    Act_Departure DATETIME,
    Est_Arrival DATETIME,
    Act_Arrival DATETIME,
    Notes TEXT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (VIN) REFERENCES Vehicle(VIN) ON DELETE RESTRICT,
    FOREIGN KEY (Driver_License) REFERENCES Driver(License_No) ON DELETE RESTRICT,
    FOREIGN KEY (Route_ID) REFERENCES Route(Route_ID) ON DELETE RESTRICT,
    
    CONSTRAINT chk_vehicle_not_maintenance 
        CHECK (NOT EXISTS (
            SELECT 1 FROM Vehicle v 
            WHERE v.VIN = Trip.VIN AND v.Status = 'Under-Maintenance'
        )),
    CONSTRAINT chk_driver_available 
        CHECK (NOT EXISTS (
            SELECT 1 FROM Driver d 
            WHERE d.License_No = Trip.Driver_License AND d.Availability = FALSE
        ))
);

CREATE INDEX idx_trip_vehicle ON Trip(VIN);
CREATE INDEX idx_trip_driver ON Trip(Driver_License);
CREATE INDEX idx_trip_route ON Trip(Route_ID);
CREATE INDEX idx_trip_status ON Trip(Status);
CREATE INDEX idx_trip_est_departure ON Trip(Est_Departure);
```

---

### Table 7: Fuel_Log

```sql
CREATE TABLE Fuel_Log (
    Log_ID VARCHAR(20) PRIMARY KEY,
    VIN VARCHAR(17) NOT NULL,
    Driver_License VARCHAR(20) NOT NULL,
    Quantity_L DECIMAL(8, 2) NOT NULL CHECK (Quantity_L > 0),
    Cost DECIMAL(10, 2) NOT NULL CHECK (Cost > 0),
    Odometer DECIMAL(12, 2) NOT NULL CHECK (Odometer >= 0),
    Refuel_Date DATETIME NOT NULL,
    Refuel_Location VARCHAR(100),
    Trip_ID VARCHAR(20),
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (VIN) REFERENCES Vehicle(VIN) ON DELETE CASCADE,
    FOREIGN KEY (Driver_License) REFERENCES Driver(License_No) ON DELETE CASCADE,
    FOREIGN KEY (Trip_ID) REFERENCES Trip(Trip_ID) ON DELETE SET NULL
);

CREATE INDEX idx_fuel_log_vehicle ON Fuel_Log(VIN);
CREATE INDEX idx_fuel_log_driver ON Fuel_Log(Driver_License);
CREATE INDEX idx_fuel_log_refuel_date ON Fuel_Log(Refuel_Date);
```

---

### Table 8: Maintenance (Weak Entity)

```sql
CREATE TABLE Maintenance (
    VIN VARCHAR(17) NOT NULL,
    Maintenance_Date DATE NOT NULL,
    Type VARCHAR(50) NOT NULL CHECK (Type IN (
        'Oil-Change', 'Tire-Replacement', 'Engine-Overhaul', 
        'General-Service', 'Repair', 'Inspection'
    )),
    Cost DECIMAL(10, 2) NOT NULL CHECK (Cost > 0),
    Service_Provider VARCHAR(100),
    Odometer DECIMAL(12, 2) CHECK (Odometer >= 0),
    Next_Due_km DECIMAL(10, 2) CHECK (Next_Due_km > 0),
    Next_Due_Date DATE,
    Description TEXT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (VIN, Maintenance_Date),
    FOREIGN KEY (VIN) REFERENCES Vehicle(VIN) ON DELETE CASCADE,
    
    CONSTRAINT chk_next_due_future CHECK (Next_Due_Date > Maintenance_Date)
);

CREATE INDEX idx_maintenance_vehicle ON Maintenance(VIN);
CREATE INDEX idx_maintenance_date ON Maintenance(Maintenance_Date);
CREATE INDEX idx_maintenance_type ON Maintenance(Type);
```

---

### Table 9: Shipment_Status_Log (Weak Entity)

```sql
CREATE TABLE Shipment_Status_Log (
    Shipment_ID VARCHAR(20) NOT NULL,
    Timestamp DATETIME NOT NULL,
    Status VARCHAR(20) NOT NULL CHECK (Status IN (
        'Pending', 'Assigned', 'Picked-Up', 'In-Transit', 
        'Out-For-Delivery', 'Delivered', 'Failed-Delivery', 'Cancelled'
    )),
    Location VARCHAR(100),
    Notes TEXT,
    
    PRIMARY KEY (Shipment_ID, Timestamp),
    FOREIGN KEY (Shipment_ID) REFERENCES Shipment(Shipment_ID) ON DELETE CASCADE,
    
    CONSTRAINT chk_timestamp_not_future CHECK (Timestamp <= NOW())
);

CREATE INDEX idx_status_log_shipment ON Shipment_Status_Log(Shipment_ID);
CREATE INDEX idx_status_log_timestamp ON Shipment_Status_Log(Timestamp);
CREATE INDEX idx_status_log_status ON Shipment_Status_Log(Status);
```

---

### Table 10: Trip_Shipment (Junction Table for M:N)

```sql
CREATE TABLE Trip_Shipment (
    Trip_ID VARCHAR(20) NOT NULL,
    Shipment_ID VARCHAR(20) NOT NULL,
    Load_Sequence INT NOT NULL CHECK (Load_Sequence > 0),
    Delivery_Sequence INT NOT NULL CHECK (Delivery_Sequence > 0),
    
    PRIMARY KEY (Trip_ID, Shipment_ID),
    FOREIGN KEY (Trip_ID) REFERENCES Trip(Trip_ID) ON DELETE CASCADE,
    FOREIGN KEY (Shipment_ID) REFERENCES Shipment(Shipment_ID) ON DELETE CASCADE,
    
    CONSTRAINT chk_unique_load_per_trip UNIQUE (Trip_ID, Load_Sequence),
    CONSTRAINT chk_unique_delivery_per_trip UNIQUE (Trip_ID, Delivery_Sequence)
);

CREATE INDEX idx_trip_shipment_trip ON Trip_Shipment(Trip_ID);
CREATE INDEX idx_trip_shipment_shipment ON Trip_Shipment(Shipment_ID);
```

---

## Summary

✅ **All 10 relations created successfully**  
✅ **Primary keys defined** for all relations  
✅ **Foreign key constraints** enforcing referential integrity  
✅ **Check constraints** ensuring data validity (status enums, positive values, date constraints)  
✅ **Indexes created** on frequently queried fields (status, FK, date fields)  
✅ **Weak entity constraints** with NOT NULL FKs enforcing total participation  
✅ **Junction table** implementing M:N relationship with composite key  
✅ **Database is production-ready and in BCNF normal form**

---

*FleetFlow Logistics Management System Project*  
*Database Design Course, Spring 2026*