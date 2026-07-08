-- ============================================================
-- FleetFlow Logistics Management System
-- Sample Data INSERT Scripts (PostgreSQL)
-- Team Representative: Nisarg Trivedi (202401129)
-- ============================================================

-- ============================================================
-- TABLE 1: Client
-- ============================================================
INSERT INTO Client (Client_ID, Name, Email, Phone, Billing_Address, Tax_ID) VALUES
('CLT001', 'Aryan Exports Pvt. Ltd.', 'aryan@aryanexports.in', '9876543210', '14, GIDC Estate, Gandhinagar, Gujarat', 'GST24AAA1234A1Z5'),
('CLT002', 'Mehta Pharma Distributors', 'contact@mehtapharma.in', '9823456781', '22, Ring Road, Ahmedabad, Gujarat', 'GST24BBB5678B2Z6'),
('CLT003', 'Reliance Retail Logistics', 'logistics@relianceretail.com', '9712345678', '7th Floor, Maker Tower, Mumbai, Maharashtra', 'GST27CCC9012C3Z7'),
('CLT004', 'Tata Steel Procurement', 'procurement@tatasteel.com', '9011234567', 'Bombay House, 24 Homi Mody St, Mumbai', 'GST27DDD3456D4Z8'),
('CLT005', 'Spice Route Foods Pvt. Ltd.', 'orders@spiceroute.in', '9654321890', '88, Industrial Area, Rajkot, Gujarat', 'GST24EEE7890E5Z9');

-- ============================================================
-- TABLE 2: Vehicle
-- ============================================================
INSERT INTO Vehicle (VIN, License_Plate, Model, Type, Capacity_kg, Fuel_Type, Status, Odometer, Insurance_Expiry, Registration_Expiry, Maintenance_Interval_km, Current_Location) VALUES
('1HGBH41JXMN109186', 'GJ01AB1234', 'Tata Prima 4028.S', 'Truck', 20000.00, 'Diesel', 'In-Use', 84500.00, '2027-03-31', '2027-06-30', 10000.00, 'Surat'),
('2T1BURHE0JC043821', 'GJ05CD5678', 'Ashok Leyland Boss', 'Truck', 16000.00, 'Diesel', 'Available', 62000.00, '2026-12-31', '2027-01-15', 8000.00, 'Gandhinagar'),
('3VWFE21C04M000001', 'MH12EF9012', 'Mahindra Bolero Pickup', 'Van', 1500.00, 'Petrol', 'Available', 41000.00, '2027-05-30', '2027-08-20', 5000.00, 'Pune'),
('4T1BF3EK8AU335853', 'GJ06GH3456', 'Eicher Pro 2095', 'Truck', 9000.00, 'Diesel', 'Under-Maintenance', 97800.00, '2026-11-30', '2026-12-31', 7500.00, 'Baroda'),
('5YJSA1DN9DFP14705', 'GJ18IJ7890', 'Tata Ace HT', 'Van', 750.00, 'CNG', 'Available', 28000.00, '2027-09-30', '2028-01-10', 6000.00, 'Gandhinagar');

-- ============================================================
-- TABLE 3: Driver
-- ============================================================
INSERT INTO Driver (License_No, Name, License_Type, Availability, License_Expiry, Phone, Email, Experience_Years, Address) VALUES
('GJ0120190012345', 'Ramesh Bhai Patel', 'HMV', TRUE, '2028-07-14', '9898001122', 'ramesh.patel@gmail.com', 12.5, 'B-12, Nava Naroda, Ahmedabad'),
('GJ0120210054321', 'Suresh Kumar Yadav', 'HGMV', TRUE, '2029-03-20', '9712334455', 'sureshk.yadav@gmail.com', 8.0, '45, Khatodara, Surat'),
('MH1220180098765', 'Prakash Nair', 'HMV', FALSE, '2027-11-05', '9823344556', 'prakash.nair@gmail.com', 15.0, '22, Andheri West, Mumbai'),
('GJ0520220011223', 'Dinesh Rathod', 'LMV', TRUE, '2030-01-17', '9611223344', 'dinesh.rathod@gmail.com', 3.5, 'C-7, Sector 21, Gandhinagar'),
('RJ1420170087654', 'Mohan Lal Sharma', 'HGMV', TRUE, '2027-06-30', '9500112233', 'mohanlal.s@gmail.com', 18.0, '5, Malviya Nagar, Jaipur');

-- ============================================================
-- TABLE 4: Route
-- ============================================================
INSERT INTO Route (Route_ID, Origin, Destination, Distance_km, Est_Duration_hours, Avg_Delay_hours) VALUES
('RTE001', 'Gandhinagar', 'Mumbai', 530.00, 9.50, 1.20),
('RTE002', 'Ahmedabad', 'Surat', 265.00, 4.50, 0.50),
('RTE003', 'Mumbai', 'Pune', 148.00, 3.00, 0.75),
('RTE004', 'Gandhinagar', 'Rajkot', 195.00, 3.50, 0.30),
('RTE005', 'Surat', 'Baroda', 98.00, 2.00, 0.20);

-- ============================================================
-- TABLE 5: Trip
-- ============================================================
INSERT INTO Trip (Trip_ID, VIN, Driver_License, Route_ID, Status, Distance_km, Est_Departure, Act_Departure, Est_Arrival, Act_Arrival, Notes) VALUES
('TRP001', '1HGBH41JXMN109186', 'GJ0120190012345', 'RTE001', 'Completed', 530.00, '2026-04-01 06:00:00', '2026-04-01 06:15:00', '2026-04-01 15:30:00', '2026-04-01 16:10:00', 'Slight delay at toll'),
('TRP002', '2T1BURHE0JC043821', 'GJ0120210054321', 'RTE002', 'Completed', 265.00, '2026-04-02 07:00:00', '2026-04-02 07:00:00', '2026-04-02 11:30:00', '2026-04-02 11:20:00', NULL),
('TRP003', '3VWFE21C04M000001', 'GJ0120190012345', 'RTE003', 'In-Transit', 148.00, '2026-04-10 09:00:00', '2026-04-10 09:05:00', '2026-04-10 12:00:00', NULL, 'Carrying fragile goods'),
('TRP004', '1HGBH41JXMN109186', 'RJ1420170087654', 'RTE004', 'Scheduled', 195.00, '2026-04-12 08:00:00', NULL, '2026-04-12 11:30:00', NULL, NULL),
('TRP005', '2T1BURHE0JC043821', 'GJ0120210054321', 'RTE005', 'Completed', 98.00, '2026-04-03 10:00:00', '2026-04-03 10:00:00', '2026-04-03 12:00:00', '2026-04-03 11:55:00', NULL),
('TRP006', '5YJSA1DN9DFP14705', 'GJ0520220011223', 'RTE002', 'Delayed', 265.00, '2026-04-09 06:30:00', '2026-04-09 08:00:00', '2026-04-09 11:00:00', NULL, 'Vehicle breakdown enroute'),
('TRP007', '3VWFE21C04M000001', 'RJ1420170087654', 'RTE003', 'Completed', 148.00, '2026-04-05 07:00:00', '2026-04-05 07:00:00', '2026-04-05 10:00:00', '2026-04-05 10:10:00', NULL),
('TRP008', '2T1BURHE0JC043821', 'GJ0120190012345', 'RTE001', 'Scheduled', 530.00, '2026-04-14 06:00:00', NULL, '2026-04-14 15:30:00', NULL, 'Priority delivery');

-- ============================================================
-- TABLE 6: Shipment
-- ============================================================
INSERT INTO Shipment (Shipment_ID, Client_ID, Cargo_Description, Weight_kg, Volume_m3, Is_Fragile, Is_Hazardous, Status, Pickup_Address, Delivery_Address, Requested_Date) VALUES
('SHP001', 'CLT001', 'Industrial Steel Pipes', 8500.00, 12.00, FALSE, FALSE, 'Delivered', '14, GIDC Estate, Gandhinagar', 'Maker Tower, Mumbai', '2026-04-01'),
('SHP002', 'CLT002', 'Pharmaceutical Tablets (Boxed)', 400.00, 2.50, TRUE, FALSE, 'Delivered', '22, Ring Road, Ahmedabad', 'Surat Medical Hub', '2026-04-02'),
('SHP003', 'CLT003', 'Electronic Appliances', 950.00, 8.00, TRUE, FALSE, 'In-Transit', '7th Floor, Maker Tower, Mumbai', 'Hinjewadi, Pune', '2026-04-10'),
('SHP004', 'CLT001', 'Raw Cotton Bales', 6000.00, 30.00, FALSE, FALSE, 'Assigned', 'Gandhinagar Warehouse', 'Rajkot Textile Park', '2026-04-12'),
('SHP005', 'CLT004', 'Steel Coils', 12000.00, 15.00, FALSE, FALSE, 'Delivered', 'Bombay House, Mumbai', 'Surat Steel Yard', '2026-04-03'),
('SHP006', 'CLT005', 'Packaged Spices', 300.00, 1.50, FALSE, FALSE, 'Delivered', 'Rajkot Industrial Area', 'Ahmedabad Spice Market', '2026-04-02'),
('SHP007', 'CLT002', 'IV Drip Solutions (Hazardous)', 200.00, 1.00, TRUE, TRUE, 'In-Transit', 'Ahmedabad Pharma', 'Surat Hospital', '2026-04-09'),
('SHP008', 'CLT003', 'Laptop Shipment', 150.00, 0.80, TRUE, FALSE, 'Delivered', 'Mumbai Tech Park', 'Pune IT Hub', '2026-04-05'),
('SHP009', 'CLT001', 'Aluminium Sheets', 9500.00, 18.00, FALSE, FALSE, 'Pending', 'Gandhinagar', 'Mumbai Port', '2026-04-14'),
('SHP010', 'CLT004', 'Chemical Drums', 3200.00, 6.00, FALSE, TRUE, 'Assigned', 'Mumbai', 'Pune Industrial Area', '2026-04-14');

-- ============================================================
-- TABLE 7: Trip_Shipment (Junction)
-- ============================================================
INSERT INTO Trip_Shipment (Trip_ID, Shipment_ID, Load_Sequence, Delivery_Sequence) VALUES
('TRP001', 'SHP001', 1, 1),
('TRP002', 'SHP002', 1, 1),
('TRP002', 'SHP006', 2, 2),
('TRP003', 'SHP003', 1, 1),
('TRP003', 'SHP007', 2, 2),
('TRP004', 'SHP004', 1, 1),
('TRP005', 'SHP005', 1, 1),
('TRP006', 'SHP007', 1, 1),
('TRP007', 'SHP008', 1, 1),
('TRP008', 'SHP009', 1, 1),
('TRP008', 'SHP010', 2, 2);

-- ============================================================
-- TABLE 8: Shipment_Status_Log (Weak Entity)
-- ============================================================
INSERT INTO Shipment_Status_Log (Shipment_ID, Timestamp, Status, Location, Notes) VALUES
('SHP001', '2026-04-01 06:15:00', 'Picked-Up', 'Gandhinagar', 'Loaded at warehouse'),
('SHP001', '2026-04-01 12:00:00', 'In-Transit', 'Vadodara Bypass', NULL),
('SHP001', '2026-04-01 16:10:00', 'Delivered', 'Mumbai', 'Received by client'),
('SHP002', '2026-04-02 07:00:00', 'Picked-Up', 'Ahmedabad', NULL),
('SHP002', '2026-04-02 11:20:00', 'Delivered', 'Surat', 'On time delivery'),
('SHP003', '2026-04-10 09:05:00', 'Picked-Up', 'Mumbai', NULL),
('SHP003', '2026-04-10 10:30:00', 'In-Transit', 'Khopoli', NULL),
('SHP005', '2026-04-03 10:00:00', 'Picked-Up', 'Mumbai', NULL),
('SHP005', '2026-04-03 11:55:00', 'Delivered', 'Surat', NULL),
('SHP007', '2026-04-09 08:00:00', 'Picked-Up', 'Ahmedabad', 'Hazardous — special handling'),
('SHP007', '2026-04-09 09:30:00', 'In-Transit', 'Ankleshwar', NULL),
('SHP008', '2026-04-05 07:00:00', 'Picked-Up', 'Mumbai', NULL),
('SHP008', '2026-04-05 10:10:00', 'Delivered', 'Pune', NULL),
('SHP009', '2026-04-11 00:00:00', 'Pending', 'Gandhinagar', 'Awaiting vehicle assignment'),
('SHP010', '2026-04-11 00:00:00', 'Assigned', 'Mumbai', 'Assigned to TRP008');

-- ============================================================
-- TABLE 9: Fuel_Log
-- ============================================================
INSERT INTO Fuel_Log (Log_ID, VIN, Driver_License, Quantity_L, Cost, Odometer, Refuel_Date, Refuel_Location, Trip_ID) VALUES
('FL001', '1HGBH41JXMN109186', 'GJ0120190012345', 120.00, 10680.00, 84000.00, '2026-04-01 05:45:00', 'HP Pump, Gandhinagar', 'TRP001'),
('FL002', '1HGBH41JXMN109186', 'GJ0120190012345', 80.00, 7120.00, 84300.00, '2026-04-01 11:30:00', 'Indian Oil, Vadodara', 'TRP001'),
('FL003', '2T1BURHE0JC043821', 'GJ0120210054321', 90.00, 8010.00, 61800.00, '2026-04-02 06:50:00', 'Bharat Petroleum, Ahmedabad', 'TRP002'),
('FL004', '3VWFE21C04M000001', 'GJ0120190012345', 45.00, 4275.00, 40800.00, '2026-04-10 08:50:00', 'Shell, Mumbai', 'TRP003'),
('FL005', '2T1BURHE0JC043821', 'GJ0120210054321', 50.00, 4450.00, 62000.00, '2026-04-03 09:50:00', 'Reliance Petro, Mumbai', 'TRP005'),
('FL006', '5YJSA1DN9DFP14705', 'GJ0520220011223', 30.00, 1800.00, 27900.00, '2026-04-09 07:30:00', 'CNG Station, Ahmedabad', 'TRP006'),
('FL007', '3VWFE21C04M000001', 'RJ1420170087654', 40.00, 3800.00, 40960.00, '2026-04-05 06:50:00', 'HP Pump, Mumbai', 'TRP007'),
('FL008', '2T1BURHE0JC043821', 'GJ0120190012345', 110.00, 9790.00, 62100.00, '2026-04-14 05:45:00', 'Indian Oil, Gandhinagar', 'TRP008');

-- ============================================================
-- TABLE 10: Maintenance (Weak Entity)
-- ============================================================
INSERT INTO Maintenance (VIN, Maintenance_Date, Type, Cost, Service_Provider, Odometer, Next_Due_km, Next_Due_Date, Description) VALUES
('1HGBH41JXMN109186', '2026-01-10', 'Oil-Change', 3500.00, 'Tata Motors Service, Ahmedabad', 74500.00, 84500.00, '2026-07-10', 'Engine oil + filter replaced'),
('2T1BURHE0JC043821', '2026-02-15', 'General-Service', 8000.00, 'Ashok Leyland ASC, Surat', 54000.00, 62000.00, '2026-08-15', 'Full service + brake check'),
('4T1BF3EK8AU335853', '2026-04-08', 'Tire-Replacement', 22000.00, 'MRF Authorized, Baroda', 97800.00, 107800.00, '2026-10-08', 'All 6 tires replaced; vehicle under maintenance'),
('3VWFE21C04M000001', '2025-12-20', 'Inspection', 1500.00, 'Mahindra Service, Pune', 36000.00, 41000.00, '2026-06-20', 'Routine fitness inspection'),
('1HGBH41JXMN109186', '2026-03-25', 'General-Service', 9500.00, 'Tata Motors Service, Ahmedabad', 81000.00, 91000.00, '2026-09-25', 'Clutch adjusted + engine overhaul prep'),
('5YJSA1DN9DFP14705', '2026-01-05', 'Oil-Change', 1800.00, 'CNG Care Center, Gandhinagar', 22000.00, 28000.00, '2026-07-05', 'CNG kit service + oil change');
