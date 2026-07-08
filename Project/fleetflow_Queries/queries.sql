-- ============================================================
-- FleetFlow Logistics Management System
-- Queries: Natural Language + SQL SELECT Solutions (PostgreSQL)
-- Team Representative: Nisarg Trivedi (202401129)
-- ============================================================

-- ============================================================
-- QUERY 1
-- Question: List all available vehicles along with their type,
--           fuel type, and current location.
-- ============================================================
SELECT VIN, License_Plate, Model, Type, Fuel_Type, Capacity_kg, Current_Location
FROM Vehicle
WHERE Status = 'Available'
ORDER BY Capacity_kg DESC;


-- ============================================================
-- QUERY 2
-- Question: Find all shipments currently In-Transit along with
--           the client name and delivery address.
-- ============================================================
SELECT s.Shipment_ID, c.Name AS Client_Name, s.Cargo_Description,
       s.Weight_kg, s.Status, s.Delivery_Address
FROM Shipment s
JOIN Client c ON s.Client_ID = c.Client_ID
WHERE s.Status = 'In-Transit';


-- ============================================================
-- QUERY 3
-- Question: For each driver, list the number of trips they
--           have completed, ordered by most trips first.
-- ============================================================
SELECT d.License_No, d.Name, d.License_Type,
       COUNT(t.Trip_ID) AS Total_Trips,
       SUM(CASE WHEN t.Status = 'Completed' THEN 1 ELSE 0 END) AS Completed_Trips
FROM Driver d
LEFT JOIN Trip t ON d.License_No = t.Driver_License
GROUP BY d.License_No, d.Name, d.License_Type
ORDER BY Total_Trips DESC;


-- ============================================================
-- QUERY 4
-- Question: Find the total fuel cost and total fuel consumed
--           per vehicle, along with the vehicle's license plate.
-- ============================================================
SELECT v.VIN, v.License_Plate, v.Model,
       COUNT(fl.Log_ID) AS Refuel_Count,
       SUM(fl.Quantity_L) AS Total_Fuel_L,
       SUM(fl.Cost) AS Total_Fuel_Cost
FROM Vehicle v
JOIN Fuel_Log fl ON v.VIN = fl.VIN
GROUP BY v.VIN, v.License_Plate, v.Model
ORDER BY Total_Fuel_Cost DESC;


-- ============================================================
-- QUERY 5
-- Question: List all shipments placed by each client along with
--           the current status. Show clients even if they have
--           no shipments.
-- ============================================================
SELECT c.Client_ID, c.Name AS Client_Name, c.Phone,
       s.Shipment_ID, s.Cargo_Description, s.Status
FROM Client c
LEFT JOIN Shipment s ON c.Client_ID = s.Client_ID
ORDER BY c.Client_ID, s.Status;


-- ============================================================
-- QUERY 6
-- Question: Find all drivers who have NEVER been assigned
--           any trip.
-- ============================================================
SELECT d.License_No, d.Name, d.License_Type, d.Experience_Years
FROM Driver d
WHERE NOT EXISTS (
    SELECT 1 FROM Trip t
    WHERE t.Driver_License = d.License_No
);


-- ============================================================
-- QUERY 7
-- Question: Which route has been used the most number of times?
--           List all routes with their trip count.
-- ============================================================
SELECT r.Route_ID, r.Origin, r.Destination, r.Distance_km,
       COUNT(t.Trip_ID) AS Times_Used
FROM Route r
LEFT JOIN Trip t ON r.Route_ID = t.Route_ID
GROUP BY r.Route_ID, r.Origin, r.Destination, r.Distance_km
ORDER BY Times_Used DESC;


-- ============================================================
-- QUERY 8
-- Question: Find all vehicles that are due for maintenance
--           (i.e., last Next_Due_km is less than or equal to
--           current odometer reading).
-- ============================================================
SELECT v.VIN, v.License_Plate, v.Model, v.Odometer,
       m.Next_Due_km, m.Next_Due_Date,
       (v.Odometer - m.Next_Due_km) AS Overdue_km
FROM Vehicle v
JOIN Maintenance m ON v.VIN = m.VIN
WHERE m.Maintenance_Date = (
    SELECT MAX(m2.Maintenance_Date)
    FROM Maintenance m2
    WHERE m2.VIN = v.VIN
)
AND m.Next_Due_km <= v.Odometer
ORDER BY Overdue_km DESC;


-- ============================================================
-- QUERY 9
-- Question: List the full details of each trip: vehicle used,
--           driver name, route (origin to destination), status,
--           and number of shipments carried.
-- ============================================================
SELECT t.Trip_ID, v.License_Plate, d.Name AS Driver_Name,
       r.Origin, r.Destination, t.Status,
       t.Est_Departure, t.Act_Arrival,
       COUNT(ts.Shipment_ID) AS Shipments_Carried
FROM Trip t
JOIN Vehicle v ON t.VIN = v.VIN
JOIN Driver d ON t.Driver_License = d.License_No
JOIN Route r ON t.Route_ID = r.Route_ID
LEFT JOIN Trip_Shipment ts ON t.Trip_ID = ts.Trip_ID
GROUP BY t.Trip_ID, v.License_Plate, d.Name, r.Origin, r.Destination,
         t.Status, t.Est_Departure, t.Act_Arrival
ORDER BY t.Est_Departure;


-- ============================================================
-- QUERY 10
-- Question: Find the total weight of cargo carried per trip.
--           Flag any trip where total weight exceeds the
--           vehicle capacity.
-- ============================================================
SELECT t.Trip_ID, v.License_Plate, v.Capacity_kg,
       SUM(s.Weight_kg) AS Total_Cargo_kg,
       CASE
           WHEN SUM(s.Weight_kg) > v.Capacity_kg THEN 'OVERLOADED'
           ELSE 'OK'
       END AS Load_Status
FROM Trip t
JOIN Vehicle v ON t.VIN = v.VIN
JOIN Trip_Shipment ts ON t.Trip_ID = ts.Trip_ID
JOIN Shipment s ON ts.Shipment_ID = s.Shipment_ID
GROUP BY t.Trip_ID, v.License_Plate, v.Capacity_kg
ORDER BY Total_Cargo_kg DESC;


-- ============================================================
-- QUERY 11
-- Question: Find clients who have placed more than 1 shipment,
--           along with the total number of shipments and
--           total weight shipped.
-- ============================================================
SELECT c.Client_ID, c.Name, c.Email,
       COUNT(s.Shipment_ID) AS Total_Shipments,
       SUM(s.Weight_kg) AS Total_Weight_kg
FROM Client c
JOIN Shipment s ON c.Client_ID = s.Client_ID
GROUP BY c.Client_ID, c.Name, c.Email
HAVING COUNT(s.Shipment_ID) > 1
ORDER BY Total_Shipments DESC;


-- ============================================================
-- QUERY 12
-- Question: For each shipment, show the most recent status
--           update (location and timestamp).
-- ============================================================
SELECT s.Shipment_ID, s.Cargo_Description, s.Status AS Current_Status,
       ssl.Timestamp AS Last_Updated, ssl.Location AS Last_Location, ssl.Notes
FROM Shipment s
JOIN Shipment_Status_Log ssl ON s.Shipment_ID = ssl.Shipment_ID
WHERE ssl.Timestamp = (
    SELECT MAX(ssl2.Timestamp)
    FROM Shipment_Status_Log ssl2
    WHERE ssl2.Shipment_ID = s.Shipment_ID
)
ORDER BY ssl.Timestamp DESC;


-- ============================================================
-- QUERY 13
-- Question: Calculate the average fuel efficiency (km per litre)
--           for each vehicle across all its completed trips.
-- ============================================================
SELECT v.VIN, v.License_Plate, v.Model,
       SUM(t.Distance_km) AS Total_Distance_km,
       SUM(fl.Quantity_L) AS Total_Fuel_L,
       ROUND(SUM(t.Distance_km) / NULLIF(SUM(fl.Quantity_L), 0), 2) AS Avg_kmpl
FROM Vehicle v
JOIN Trip t ON v.VIN = t.VIN
JOIN Fuel_Log fl ON v.VIN = fl.VIN AND fl.Trip_ID = t.Trip_ID
WHERE t.Status = 'Completed'
GROUP BY v.VIN, v.License_Plate, v.Model
ORDER BY Avg_kmpl DESC;


-- ============================================================
-- QUERY 14
-- Question: List all hazardous shipments that are currently
--           In-Transit, along with the driver handling them
--           and the vehicle being used.
-- ============================================================
SELECT s.Shipment_ID, s.Cargo_Description, s.Weight_kg,
       d.Name AS Driver_Name, d.Phone AS Driver_Phone,
       v.License_Plate, v.Type AS Vehicle_Type,
       r.Origin, r.Destination
FROM Shipment s
JOIN Trip_Shipment ts ON s.Shipment_ID = ts.Shipment_ID
JOIN Trip t ON ts.Trip_ID = t.Trip_ID
JOIN Driver d ON t.Driver_License = d.License_No
JOIN Vehicle v ON t.VIN = v.VIN
JOIN Route r ON t.Route_ID = r.Route_ID
WHERE s.Is_Hazardous = TRUE
  AND s.Status = 'In-Transit';


-- ============================================================
-- QUERY 15
-- Question: Find drivers who have driven on more than one
--           distinct route, showing which routes they covered.
-- ============================================================
SELECT d.License_No, d.Name, d.Experience_Years,
       COUNT(DISTINCT t.Route_ID) AS Distinct_Routes,
       STRING_AGG(DISTINCT (r.Origin || ' to ' || r.Destination), ' | ') AS Routes_Covered
FROM Driver d
JOIN Trip t ON d.License_No = t.Driver_License
JOIN Route r ON t.Route_ID = r.Route_ID
GROUP BY d.License_No, d.Name, d.Experience_Years
HAVING COUNT(DISTINCT t.Route_ID) > 1
ORDER BY Distinct_Routes DESC;
