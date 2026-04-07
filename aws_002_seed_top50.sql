
CREATE TABLE public.garages (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    address VARCHAR(500),
    lat DECIMAL(10, 8),
    lng DECIMAL(11, 8),
    total_spots INTEGER,
    levels INTEGER,
    rate DECIMAL(10, 2),
    hours VARCHAR(255),
    type VARCHAR(100),
    source VARCHAR(100),
    rating DECIMAL(3, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE public.garages 
ALTER COLUMN rate TYPE VARCHAR(50);

-- ── 1. NEW YORK CITY, NY ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Times Square Garage', '255 W 43rd St, New York, NY', 40.7580, -73.9855, 800, 8, '$45/day', '24/7', 'garage', 'seed', 4.0),
('Midtown East Parking', '150 E 50th St, New York, NY', 40.7571, -73.9722, 500, 6, '$35/day', '24/7', 'garage', 'seed', 3.8),
('Financial District Garage', '70 Pine St, New York, NY', 40.7066, -74.0079, 600, 5, '$40/day', '24/7', 'garage', 'seed', 3.9),
('Chelsea Parking', '260 W 26th St, New York, NY', 40.7468, -73.9956, 350, 4, '$30/day', '6AM-12AM', 'garage', 'seed', 4.1),
('SoHo Municipal Lot', '200 Lafayette St, New York, NY', 40.7228, -73.9982, 200, 3, '$38/day', '24/7', 'garage', 'seed', 3.7);

-- ── 2. LOS ANGELES, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('DTLA Central Garage', '524 S Main St, Los Angeles, CA', 34.0467, -118.2505, 1200, 7, '$20/day', '24/7', 'garage', 'seed', 4.0),
('Hollywood & Highland Parking', '6801 Hollywood Blvd, Los Angeles, CA', 34.1022, -118.3395, 800, 6, '$3/15min', '24/7', 'garage', 'seed', 3.6),
('LA Live Parking', '800 W Olympic Blvd, Los Angeles, CA', 34.0453, -118.2673, 900, 5, '$25/event', '24/7', 'garage', 'seed', 3.9),
('Santa Monica Structure 5', '1235 2nd St, Santa Monica, CA', 34.0158, -118.4953, 700, 6, '$2/hr', '24/7', 'garage', 'seed', 4.2),
('Pershing Square Garage', '532 S Olive St, Los Angeles, CA', 34.0485, -118.2530, 2000, 4, '$10/day', '24/7', 'garage', 'seed', 3.5);

-- ── 3. CHICAGO, IL ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Millennium Park Garage', '5 S Columbus Dr, Chicago, IL', 41.8830, -87.6237, 2200, 5, '$38/day', '24/7', 'garage', 'seed', 4.1),
('Loop Parking Center', '170 W Randolph St, Chicago, IL', 41.8843, -87.6340, 900, 8, '$32/day', '24/7', 'garage', 'seed', 3.8),
('Navy Pier Parking', '600 E Grand Ave, Chicago, IL', 41.8917, -87.6063, 1500, 3, '$28/day', '5AM-1AM', 'garage', 'seed', 3.7),
('River North Garage', '520 N Clark St, Chicago, IL', 41.8907, -87.6318, 600, 6, '$25/day', '24/7', 'garage', 'seed', 4.0),
('Wicker Park Lot', '1601 N Milwaukee Ave, Chicago, IL', 41.9096, -87.6745, 80, 1, '$3/hr', '7AM-10PM', 'lot', 'seed', 3.5);

-- ── 4. HOUSTON, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Houston Garage', '1111 Main St, Houston, TX', 29.7544, -95.3632, 1800, 6, '$15/day', '24/7', 'garage', 'seed', 3.9),
('Galleria Parking', '5085 Westheimer Rd, Houston, TX', 29.7399, -95.4618, 2500, 4, 'Free', '6AM-11PM', 'garage', 'seed', 4.0),
('Medical Center Garage', '6411 Fannin St, Houston, TX', 29.7067, -95.3972, 1200, 8, '$12/day', '24/7', 'garage', 'seed', 3.7),
('Midtown Surface Lot', '2310 Main St, Houston, TX', 29.7434, -95.3717, 120, 1, '$2/hr', '6AM-12AM', 'lot', 'seed', 3.4),
('Theater District Garage', '505 Texas Ave, Houston, TX', 29.7598, -95.3611, 900, 5, '$18/day', '24/7', 'garage', 'seed', 4.1);

-- ── 5. PHOENIX, AZ ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Phoenix Garage', '20 E Jefferson St, Phoenix, AZ', 33.4470, -112.0733, 1500, 5, '$10/day', '24/7', 'garage', 'seed', 3.8),
('CityScape Parking', '1 E Washington St, Phoenix, AZ', 33.4487, -112.0736, 1000, 6, '$12/day', '24/7', 'garage', 'seed', 4.0),
('Tempe Town Lake Lot', '80 W Rio Salado Pkwy, Tempe, AZ', 33.4307, -111.9438, 400, 1, '$5/day', '5AM-11PM', 'lot', 'seed', 3.9),
('Scottsdale Quarter Parking', '15059 N Scottsdale Rd, Scottsdale, AZ', 33.6177, -111.8981, 2000, 3, 'Free', '24/7', 'garage', 'seed', 4.2),
('Sky Harbor Economy Lot', '3400 E Sky Harbor Blvd, Phoenix, AZ', 33.4352, -112.0097, 5000, 1, '$8/day', '24/7', 'lot', 'seed', 3.5);

-- ── 6. PHILADELPHIA, PA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Philadelphia Auto Park', '1220 Filbert St, Philadelphia, PA', 39.9546, -75.1595, 700, 6, '$28/day', '24/7', 'garage', 'seed', 3.8),
('Independence Mall Garage', '35 N 6th St, Philadelphia, PA', 39.9501, -75.1490, 500, 4, '$22/day', '24/7', 'garage', 'seed', 4.0),
('Rittenhouse Parking', '2015 Walnut St, Philadelphia, PA', 39.9494, -75.1741, 400, 5, '$25/day', '6AM-12AM', 'garage', 'seed', 3.9),
('University City Lot', '3401 Walnut St, Philadelphia, PA', 39.9525, -75.1911, 300, 1, '$3/hr', '7AM-11PM', 'lot', 'seed', 3.6),
('Old City Garage', '147 N 2nd St, Philadelphia, PA', 39.9517, -75.1419, 350, 3, '$20/day', '24/7', 'garage', 'seed', 4.1);

-- ── 7. SAN ANTONIO, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Riverwalk Parking Garage', '217 Losoya St, San Antonio, TX', 29.4248, -98.4891, 800, 5, '$15/day', '24/7', 'garage', 'seed', 3.9),
('Market Square Lot', '514 W Commerce St, San Antonio, TX', 29.4255, -98.4981, 200, 1, '$8/day', '6AM-11PM', 'lot', 'seed', 3.7),
('Convention Center Garage', '210 E Market St, San Antonio, TX', 29.4224, -98.4835, 1500, 4, '$18/day', '24/7', 'garage', 'seed', 4.0),
('Pearl District Parking', '312 Pearl Pkwy, San Antonio, TX', 29.4428, -98.4801, 600, 3, '$5/day', '24/7', 'garage', 'seed', 4.2),
('Alamo Visitor Lot', '315 E Houston St, San Antonio, TX', 29.4261, -98.4854, 150, 1, '$12/day', '8AM-9PM', 'lot', 'seed', 3.5);

-- ── 8. SAN DIEGO, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Gaslamp Quarter Garage', '470 K St, San Diego, CA', 32.7109, -117.1597, 900, 7, '$20/day', '24/7', 'garage', 'seed', 4.0),
('Horton Plaza Parking', '324 Horton Plaza, San Diego, CA', 32.7152, -117.1615, 1500, 6, '$10/3hr', '24/7', 'garage', 'seed', 3.8),
('Seaport Village Lot', '849 W Harbor Dr, San Diego, CA', 32.7091, -117.1692, 400, 1, '$2/hr', '6AM-11PM', 'lot', 'seed', 4.1),
('Little Italy Garage', '1615 India St, San Diego, CA', 32.7254, -117.1686, 500, 4, '$15/day', '24/7', 'garage', 'seed', 3.9),
('Balboa Park Lot', '1549 El Prado, San Diego, CA', 32.7316, -117.1487, 300, 1, 'Free', '24/7', 'lot', 'seed', 4.3);

-- ── 9. DALLAS, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Dallas Arts District Garage', '2010 Flora St, Dallas, TX', 32.7899, -96.7987, 800, 5, '$12/day', '24/7', 'garage', 'seed', 4.0),
('Deep Ellum Lot', '2636 Main St, Dallas, TX', 32.7834, -96.7830, 200, 1, '$10/evening', '24/7', 'lot', 'seed', 3.6),
('Reunion Tower Parking', '300 Reunion Blvd, Dallas, TX', 32.7755, -96.8090, 1200, 4, '$15/day', '24/7', 'garage', 'seed', 3.9),
('Uptown Dallas Garage', '3699 McKinney Ave, Dallas, TX', 32.8052, -96.7976, 600, 6, '$8/day', '24/7', 'garage', 'seed', 4.1),
('West End Structure', '500 S Houston St, Dallas, TX', 32.7811, -96.8027, 400, 3, '$10/day', '6AM-12AM', 'garage', 'seed', 3.7);

-- ── 10. AUSTIN, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Congress Ave Garage', '201 E 2nd St, Austin, TX', 30.2639, -97.7427, 800, 5, '$15/day', '24/7', 'garage', 'seed', 3.9),
('6th Street Lot', '415 E 6th St, Austin, TX', 30.2673, -97.7381, 150, 1, '$20/evening', '24/7', 'lot', 'seed', 3.5),
('State Capitol Garage', '1201 San Jacinto Blvd, Austin, TX', 30.2741, -97.7398, 1000, 4, '$12/day', '6AM-10PM', 'garage', 'seed', 4.0),
('South Congress Lot', '1601 S Congress Ave, Austin, TX', 30.2489, -97.7489, 100, 1, '$3/hr', '8AM-10PM', 'lot', 'seed', 3.8),
('Domain Parking', '11410 Century Oaks Ter, Austin, TX', 30.4020, -97.7252, 2500, 3, 'Free', '24/7', 'garage', 'seed', 4.2);

-- ── 11. SAN JOSE, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('San Jose Convention Garage', '150 W San Carlos St, San Jose, CA', 37.3293, -121.8890, 1200, 6, '$15/day', '24/7', 'garage', 'seed', 3.9),
('San Pedro Square Lot', '87 N San Pedro St, San Jose, CA', 37.3355, -121.8929, 300, 1, '$2/hr', '24/7', 'lot', 'seed', 3.7),
('Santana Row Parking', '377 Santana Row, San Jose, CA', 37.3208, -121.9479, 2000, 4, 'Free', '24/7', 'garage', 'seed', 4.3),
('DTSJ Market Garage', '40 S Market St, San Jose, CA', 37.3340, -121.8899, 500, 5, '$12/day', '6AM-11PM', 'garage', 'seed', 3.8),
('Japantown Lot', '565 N 6th St, San Jose, CA', 37.3480, -121.8868, 100, 1, '$5/day', '7AM-10PM', 'lot', 'seed', 4.0);

-- ── 12. JACKSONVILLE, FL ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Jax Garage', '40 E Bay St, Jacksonville, FL', 30.3263, -81.6545, 800, 5, '$10/day', '24/7', 'garage', 'seed', 3.8),
('Riverside Lot', '853 Riverside Ave, Jacksonville, FL', 30.3169, -81.6687, 150, 1, '$5/day', '6AM-10PM', 'lot', 'seed', 3.6),
('Landing Garage', '2 Independent Dr, Jacksonville, FL', 30.3249, -81.6579, 600, 4, '$12/day', '24/7', 'garage', 'seed', 3.9),
('San Marco Lot', '1541 San Marco Blvd, Jacksonville, FL', 30.3117, -81.6503, 80, 1, '$3/hr', '8AM-9PM', 'lot', 'seed', 4.0),
('Springfield Garage', '119 E 3rd St, Jacksonville, FL', 30.3360, -81.6490, 400, 3, '$8/day', '24/7', 'garage', 'seed', 3.7);

-- ── 13. FORT WORTH, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Sundance Square Garage', '420 Main St, Fort Worth, TX', 32.7541, -97.3308, 1000, 5, '$10/day', '24/7', 'garage', 'seed', 4.1),
('Stockyards Lot', '130 E Exchange Ave, Fort Worth, TX', 32.7862, -97.3461, 300, 1, '$10/day', '24/7', 'lot', 'seed', 3.7),
('Convention Center Parking', '1201 Houston St, Fort Worth, TX', 32.7485, -97.3296, 1500, 4, '$15/day', '24/7', 'garage', 'seed', 3.9),
('Near Southside Lot', '1501 Hemphill St, Fort Worth, TX', 32.7365, -97.3296, 100, 1, '$3/hr', '7AM-10PM', 'lot', 'seed', 3.8),
('Cultural District Garage', '3333 Camp Bowie Blvd, Fort Worth, TX', 32.7489, -97.3653, 500, 3, '$8/day', '6AM-11PM', 'garage', 'seed', 4.2);

-- ── 14. COLUMBUS, OH ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Capitol Square Garage', '65 E State St, Columbus, OH', 39.9622, -82.9983, 900, 6, '$12/day', '24/7', 'garage', 'seed', 3.9),
('Short North Lot', '750 N High St, Columbus, OH', 39.9770, -83.0026, 200, 1, '$3/hr', '24/7', 'lot', 'seed', 3.7),
('Arena District Garage', '325 John H McConnell Blvd, Columbus, OH', 39.9686, -83.0124, 1200, 4, '$15/event', '24/7', 'garage', 'seed', 4.0),
('German Village Lot', '588 S 3rd St, Columbus, OH', 39.9496, -82.9912, 80, 1, '$2/hr', '7AM-10PM', 'lot', 'seed', 4.1),
('Easton Town Parking', '3900 Easton Station, Columbus, OH', 40.0506, -82.9134, 3000, 3, 'Free', '24/7', 'garage', 'seed', 4.0);

-- ── 15. INDIANAPOLIS, IN ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Circle Centre Garage', '49 W Maryland St, Indianapolis, IN', 39.7662, -86.1575, 1800, 6, '$18/day', '24/7', 'garage', 'seed', 3.8),
('Monument Circle Lot', '1 Monument Cir, Indianapolis, IN', 39.7684, -86.1580, 200, 1, '$3/hr', '6AM-10PM', 'lot', 'seed', 4.0),
('Lucas Oil Parking', '500 S Capitol Ave, Indianapolis, IN', 39.7601, -86.1638, 3000, 2, '$20/event', '24/7', 'garage', 'seed', 3.7),
('Mass Ave Garage', '445 N Alabama St, Indianapolis, IN', 39.7742, -86.1480, 500, 4, '$10/day', '24/7', 'garage', 'seed', 4.1),
('Broad Ripple Lot', '6259 N College Ave, Indianapolis, IN', 39.8685, -86.1445, 100, 1, 'Free', '24/7', 'lot', 'seed', 3.9);

-- ── 16. CHARLOTTE, NC ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Uptown Charlotte Garage', '210 E Trade St, Charlotte, NC', 35.2271, -80.8394, 1500, 7, '$15/day', '24/7', 'garage', 'seed', 3.9),
('NoDa Lot', '3015 N Davidson St, Charlotte, NC', 35.2454, -80.8159, 100, 1, '$5/evening', '24/7', 'lot', 'seed', 3.6),
('South End Garage', '2115 South Blvd, Charlotte, NC', 35.2114, -80.8549, 600, 4, '$10/day', '6AM-11PM', 'garage', 'seed', 4.0),
('Spectrum Center Lot', '333 E Trade St, Charlotte, NC', 35.2251, -80.8392, 2000, 2, '$25/event', '24/7', 'lot', 'seed', 3.7),
('Plaza Midwood Lot', '1822 Central Ave, Charlotte, NC', 35.2193, -80.8098, 80, 1, '$2/hr', '8AM-10PM', 'lot', 'seed', 4.1);

-- ── 17. SAN FRANCISCO, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Union Square Garage', '333 Post St, San Francisco, CA', 37.7879, -122.4070, 985, 4, '$7/hr', '24/7', 'garage', 'seed', 4.0),
('Pier 39 Parking', '2801 Leavenworth St, San Francisco, CA', 37.8087, -122.4130, 1500, 5, '$45/day', '24/7', 'garage', 'seed', 3.6),
('SOMA Garage', '355 5th St, San Francisco, CA', 37.7817, -122.4012, 400, 3, '$30/day', '24/7', 'garage', 'seed', 3.8),
('Mission District Lot', '2137 Mission St, San Francisco, CA', 37.7627, -122.4195, 80, 1, '$3/hr', '7AM-11PM', 'lot', 'seed', 3.5),
('Embarcadero Center Garage', '4 Embarcadero Ctr, San Francisco, CA', 37.7950, -122.3991, 2000, 6, '$40/day', '24/7', 'garage', 'seed', 4.1);

-- ── 18. SEATTLE, WA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Pike Place Garage', '1531 Western Ave, Seattle, WA', 47.6088, -122.3417, 700, 5, '$6/hr', '24/7', 'garage', 'seed', 3.9),
('Pacific Place Parking', '600 Pine St, Seattle, WA', 47.6131, -122.3359, 1000, 8, '$35/day', '24/7', 'garage', 'seed', 4.0),
('Pioneer Square Lot', '100 S King St, Seattle, WA', 47.5987, -122.3318, 200, 1, '$25/day', '24/7', 'lot', 'seed', 3.5),
('Capitol Hill Garage', '1615 Broadway, Seattle, WA', 47.6145, -122.3210, 400, 4, '$18/day', '6AM-12AM', 'garage', 'seed', 3.8),
('South Lake Union Garage', '2021 7th Ave, Seattle, WA', 47.6189, -122.3385, 1500, 6, '$30/day', '24/7', 'garage', 'seed', 4.1);

-- ── 19. DENVER, CO ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('16th Street Mall Garage', '1530 Blake St, Denver, CO', 39.7504, -104.9991, 900, 5, '$15/day', '24/7', 'garage', 'seed', 3.9),
('LoDo Parking', '1900 Wazee St, Denver, CO', 39.7531, -104.9992, 400, 3, '$20/day', '24/7', 'garage', 'seed', 3.7),
('Coors Field Lot', '2001 Blake St, Denver, CO', 39.7559, -104.9942, 1500, 1, '$25/event', '24/7', 'lot', 'seed', 3.6),
('RiNo Art District Lot', '2901 Brighton Blvd, Denver, CO', 39.7653, -104.9810, 200, 1, '$5/day', '6AM-11PM', 'lot', 'seed', 4.0),
('Cherry Creek Garage', '3000 E 1st Ave, Denver, CO', 39.7176, -104.9538, 1800, 4, 'Free', '24/7', 'garage', 'seed', 4.2);

-- ── 20. WASHINGTON, DC ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('National Mall Garage', '900 Ohio Dr SW, Washington, DC', 38.8847, -77.0360, 800, 3, '$25/day', '24/7', 'garage', 'seed', 3.8),
('Georgetown Parking', '3222 M St NW, Washington, DC', 38.9055, -77.0610, 400, 4, '$20/day', '24/7', 'garage', 'seed', 3.9),
('Union Station Garage', '50 Massachusetts Ave NE, Washington, DC', 38.8974, -77.0065, 1500, 6, '$28/day', '24/7', 'garage', 'seed', 4.0),
('Dupont Circle Lot', '1616 P St NW, Washington, DC', 38.9103, -77.0383, 150, 1, '$4/hr', '7AM-10PM', 'lot', 'seed', 3.6),
('Capitol Hill Garage', '400 1st St SE, Washington, DC', 38.8856, -77.0036, 600, 5, '$22/day', '24/7', 'garage', 'seed', 4.1);

-- ── 21. NASHVILLE, TN ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Broadway Garage', '170 4th Ave N, Nashville, TN', 36.1610, -86.7766, 1000, 5, '$20/day', '24/7', 'garage', 'seed', 3.9),
('Music Row Lot', '1005 16th Ave S, Nashville, TN', 36.1517, -86.7934, 150, 1, '$10/day', '24/7', 'lot', 'seed', 3.7),
('Bridgestone Arena Garage', '501 Broadway, Nashville, TN', 36.1592, -86.7785, 1500, 4, '$25/event', '24/7', 'garage', 'seed', 3.8),
('The Gulch Parking', '400 11th Ave S, Nashville, TN', 36.1523, -86.7865, 600, 6, '$15/day', '24/7', 'garage', 'seed', 4.1),
('East Nashville Lot', '1003 Woodland St, Nashville, TN', 36.1713, -86.7592, 80, 1, '$5/day', '7AM-11PM', 'lot', 'seed', 4.0);

-- ── 22. OKLAHOMA CITY, OK ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Bricktown Garage', '201 E Reno Ave, Oklahoma City, OK', 35.4642, -97.5085, 900, 4, '$10/day', '24/7', 'garage', 'seed', 3.9),
('Automobile Alley Lot', '701 N Broadway Ave, Oklahoma City, OK', 35.4779, -97.5137, 200, 1, '$5/day', '6AM-10PM', 'lot', 'seed', 3.7),
('Paycom Center Parking', '100 W Reno Ave, Oklahoma City, OK', 35.4634, -97.5151, 1500, 3, '$15/event', '24/7', 'garage', 'seed', 3.8),
('Midtown OKC Lot', '1030 NW 10th St, Oklahoma City, OK', 35.4811, -97.5227, 100, 1, '$3/hr', '7AM-9PM', 'lot', 'seed', 4.0),
('Devon Tower Garage', '333 W Sheridan Ave, Oklahoma City, OK', 35.4676, -97.5207, 800, 6, '$12/day', '24/7', 'garage', 'seed', 4.1);

-- ── 23. EL PASO, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown El Paso Garage', '301 E Main Dr, El Paso, TX', 31.7587, -106.4452, 600, 4, '$8/day', '24/7', 'garage', 'seed', 3.8),
('UTEP Parking Garage', '500 W University Ave, El Paso, TX', 31.7699, -106.5048, 1200, 3, '$5/day', '6AM-10PM', 'garage', 'seed', 3.7),
('Cielo Vista Lot', '8401 Gateway Blvd W, El Paso, TX', 31.7840, -106.3645, 2000, 1, 'Free', '24/7', 'lot', 'seed', 4.0),
('Montecillo Lot', '4910 Stanton St, El Paso, TX', 31.7725, -106.4282, 300, 1, '$3/hr', '7AM-11PM', 'lot', 'seed', 3.9),
('Sunland Park Mall Garage', '750 Sunland Park Dr, El Paso, TX', 31.7859, -106.5327, 1500, 2, 'Free', '24/7', 'garage', 'seed', 3.6);

-- ── 24. BOSTON, MA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Boston Common Garage', '0 Charles St, Boston, MA', 42.3554, -71.0655, 1400, 4, '$38/day', '24/7', 'garage', 'seed', 3.8),
('Seaport Parking', '88 Seaport Blvd, Boston, MA', 42.3518, -71.0445, 600, 5, '$35/day', '24/7', 'garage', 'seed', 4.0),
('Fenway Garage', '1330 Boylston St, Boston, MA', 42.3447, -71.0983, 800, 3, '$45/event', '24/7', 'garage', 'seed', 3.6),
('North End Lot', '270 Atlantic Ave, Boston, MA', 42.3617, -71.0517, 200, 1, '$30/day', '24/7', 'lot', 'seed', 3.5),
('Back Bay Garage', '60 Clarendon St, Boston, MA', 42.3499, -71.0732, 900, 6, '$40/day', '24/7', 'garage', 'seed', 4.1);

-- ── 25. PORTLAND, OR ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Pioneer Courthouse Garage', '730 SW Mill St, Portland, OR', 45.5186, -122.6773, 700, 5, '$18/day', '24/7', 'garage', 'seed', 3.9),
('Pearl District Garage', '1231 NW 12th Ave, Portland, OR', 45.5314, -122.6827, 500, 4, '$15/day', '24/7', 'garage', 'seed', 4.1),
('Lloyd Center Parking', '2201 Lloyd Center, Portland, OR', 45.5340, -122.6494, 2500, 3, 'Free', '24/7', 'garage', 'seed', 3.7),
('Hawthorne Lot', '3535 SE Hawthorne Blvd, Portland, OR', 45.5119, -122.6281, 80, 1, '$2/hr', '8AM-10PM', 'lot', 'seed', 4.0),
('Alberta Arts Lot', '2500 NE Alberta St, Portland, OR', 45.5590, -122.6439, 60, 1, 'Free', '24/7', 'lot', 'seed', 3.8);

-- ── 26. LAS VEGAS, NV ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Aria Self-Park', '3730 S Las Vegas Blvd, Las Vegas, NV', 36.1072, -115.1727, 3000, 6, 'Free', '24/7', 'garage', 'seed', 4.0),
('Fremont Street Garage', '435 Fremont St, Las Vegas, NV', 36.1700, -115.1419, 1200, 4, '$10/day', '24/7', 'garage', 'seed', 3.8),
('Container Park Lot', '707 Fremont St, Las Vegas, NV', 36.1676, -115.1363, 200, 1, '$5/day', '24/7', 'lot', 'seed', 3.9),
('Fashion Show Mall Parking', '3200 S Las Vegas Blvd, Las Vegas, NV', 36.1268, -115.1700, 2500, 5, 'Free', '24/7', 'garage', 'seed', 4.1),
('Wynn Self-Park', '3131 S Las Vegas Blvd, Las Vegas, NV', 36.1293, -115.1663, 4000, 7, 'Free', '24/7', 'garage', 'seed', 4.2);

-- ── 27. MEMPHIS, TN ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Beale Street Garage', '180 Peabody Pl, Memphis, TN', 35.1395, -90.0526, 600, 4, '$10/day', '24/7', 'garage', 'seed', 3.7),
('FedExForum Parking', '191 Beale St, Memphis, TN', 35.1382, -90.0505, 1500, 3, '$20/event', '24/7', 'garage', 'seed', 3.8),
('Overton Square Lot', '2105 Madison Ave, Memphis, TN', 35.1394, -90.0134, 200, 1, '$5/day', '24/7', 'lot', 'seed', 4.0),
('Mud Island Lot', '125 N Front St, Memphis, TN', 35.1520, -90.0568, 400, 1, '$8/day', '6AM-11PM', 'lot', 'seed', 3.9),
('Crosstown Concourse Garage', '1350 Concourse Ave, Memphis, TN', 35.1521, -90.0199, 500, 3, '$5/day', '24/7', 'garage', 'seed', 4.2);

-- ── 28. LOUISVILLE, KY ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('4th Street Live Garage', '411 S 4th St, Louisville, KY', 38.2541, -85.7568, 800, 5, '$12/day', '24/7', 'garage', 'seed', 3.9),
('NuLu Lot', '722 E Market St, Louisville, KY', 38.2540, -85.7375, 100, 1, '$5/day', '24/7', 'lot', 'seed', 4.0),
('Ali Center Garage', '144 N 6th St, Louisville, KY', 38.2578, -85.7614, 500, 4, '$10/day', '24/7', 'garage', 'seed', 3.8),
('Bardstown Road Lot', '1580 Bardstown Rd, Louisville, KY', 38.2357, -85.7189, 60, 1, '$2/hr', '8AM-11PM', 'lot', 'seed', 4.1),
('Louisville Slugger Garage', '800 W Main St, Louisville, KY', 38.2582, -85.7680, 600, 3, '$15/event', '24/7', 'garage', 'seed', 3.7);

-- ── 29. BALTIMORE, MD ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Inner Harbor Garage', '55 Market Pl, Baltimore, MD', 39.2864, -76.6088, 1200, 5, '$25/day', '24/7', 'garage', 'seed', 3.8),
('Fells Point Lot', '801 S Caroline St, Baltimore, MD', 39.2817, -76.5919, 200, 1, '$15/day', '24/7', 'lot', 'seed', 3.7),
('Camden Yards Garage', '333 W Camden St, Baltimore, MD', 39.2838, -76.6216, 2000, 4, '$25/event', '24/7', 'garage', 'seed', 3.9),
('Federal Hill Lot', '20 E Cross St, Baltimore, MD', 39.2787, -76.6114, 100, 1, '$3/hr', '7AM-11PM', 'lot', 'seed', 4.0),
('Harbor East Garage', '700 S Caroline St, Baltimore, MD', 39.2839, -76.5924, 800, 6, '$20/day', '24/7', 'garage', 'seed', 4.1);

-- ── 30. MILWAUKEE, WI ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Third Ward Garage', '309 N Water St, Milwaukee, WI', 43.0335, -87.9087, 700, 5, '$12/day', '24/7', 'garage', 'seed', 4.0),
('Fiserv Forum Parking', '1111 Vel R Phillips Ave, Milwaukee, WI', 43.0451, -87.9172, 1500, 3, '$20/event', '24/7', 'garage', 'seed', 3.8),
('Brady Street Lot', '1227 N Van Buren St, Milwaukee, WI', 43.0541, -87.9020, 100, 1, '$3/hr', '7AM-10PM', 'lot', 'seed', 3.9),
('Bayview Lot', '2671 S Kinnickinnic Ave, Milwaukee, WI', 42.9997, -87.8961, 60, 1, 'Free', '24/7', 'lot', 'seed', 4.1),
('Lakefront Parking', '500 N Harbor Dr, Milwaukee, WI', 43.0384, -87.8981, 400, 2, '$10/day', '5AM-12AM', 'garage', 'seed', 3.7);

-- ── 31. ALBUQUERQUE, NM ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Old Town Garage', '303 Romero St NW, Albuquerque, NM', 35.0937, -106.6694, 400, 3, '$5/day', '24/7', 'garage', 'seed', 3.9),
('Downtown ABQ Lot', '401 Tijeras Ave NW, Albuquerque, NM', 35.0854, -106.6521, 200, 1, '$3/hr', '6AM-10PM', 'lot', 'seed', 3.7),
('Uptown Parking', '6600 Menaul Blvd NE, Albuquerque, NM', 35.1105, -106.5828, 1500, 2, 'Free', '24/7', 'garage', 'seed', 4.0),
('Nob Hill Lot', '3500 Central Ave SE, Albuquerque, NM', 35.0783, -106.6088, 80, 1, '$2/hr', '8AM-10PM', 'lot', 'seed', 4.1),
('Sawmill Market Garage', '1909 Bellamah Ave NW, Albuquerque, NM', 35.0966, -106.6596, 300, 2, '$5/day', '24/7', 'garage', 'seed', 4.2);

-- ── 32. TUCSON, AZ ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Tucson Garage', '110 E Pennington St, Tucson, AZ', 32.2220, -110.9682, 600, 4, '$8/day', '24/7', 'garage', 'seed', 3.8),
('4th Avenue Lot', '300 E 4th St, Tucson, AZ', 32.2261, -110.9643, 100, 1, '$2/hr', '6AM-10PM', 'lot', 'seed', 3.9),
('UA Main Gate Garage', '1000 E Speedway Blvd, Tucson, AZ', 32.2318, -110.9500, 1200, 5, '$6/day', '24/7', 'garage', 'seed', 3.7),
('La Encantada Parking', '2905 E Skyline Dr, Tucson, AZ', 32.3355, -110.9102, 800, 2, 'Free', '24/7', 'garage', 'seed', 4.2),
('Mercado San Agustin Lot', '100 S Avenida del Convento, Tucson, AZ', 32.2165, -110.9771, 150, 1, 'Free', '24/7', 'lot', 'seed', 4.0);

-- ── 33. FRESNO, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Fresno Garage', '844 Van Ness Ave, Fresno, CA', 36.7360, -119.7882, 500, 4, '$5/day', '24/7', 'garage', 'seed', 3.7),
('Tower District Lot', '1201 N Wishon Ave, Fresno, CA', 36.7554, -119.7899, 100, 1, '$2/hr', '8AM-10PM', 'lot', 'seed', 3.8),
('River Park Parking', '71 E Via la Plata, Fresno, CA', 36.8385, -119.7691, 2000, 2, 'Free', '24/7', 'garage', 'seed', 4.1),
('Chukchansi Park Lot', '1800 Tulare St, Fresno, CA', 36.7329, -119.7923, 1200, 1, '$10/event', '24/7', 'lot', 'seed', 3.6),
('Fashion Fair Parking', '645 E Shaw Ave, Fresno, CA', 36.8049, -119.7697, 1500, 2, 'Free', '24/7', 'garage', 'seed', 4.0);

-- ── 34. SACRAMENTO, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Capitol Garage', '1020 10th St, Sacramento, CA', 38.5779, -121.4937, 800, 5, '$12/day', '24/7', 'garage', 'seed', 3.9),
('Old Sacramento Lot', '101 I St, Sacramento, CA', 38.5838, -121.5051, 300, 1, '$10/day', '6AM-12AM', 'lot', 'seed', 3.8),
('Midtown Garage', '2020 J St, Sacramento, CA', 38.5742, -121.4825, 400, 4, '$8/day', '24/7', 'garage', 'seed', 4.0),
('DOCO Parking', '600 J St, Sacramento, CA', 38.5800, -121.4992, 1500, 6, '$15/event', '24/7', 'garage', 'seed', 3.7),
('East Sac Lot', '5400 Folsom Blvd, Sacramento, CA', 38.5568, -121.4503, 100, 1, 'Free', '24/7', 'lot', 'seed', 4.1);

-- ── 35. MESA, AZ ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Mesa Garage', '80 E 1st St, Mesa, AZ', 33.4152, -111.8315, 500, 3, '$5/day', '24/7', 'garage', 'seed', 3.8),
('Superstition Springs Lot', '6555 E Southern Ave, Mesa, AZ', 33.3918, -111.7243, 2000, 1, 'Free', '24/7', 'lot', 'seed', 4.0),
('Riverview Parking', '2100 W Rio Salado Pkwy, Mesa, AZ', 33.4340, -111.8636, 600, 2, '$3/hr', '6AM-11PM', 'garage', 'seed', 3.9),
('Mesa Arts Center Garage', '1 E Main St, Mesa, AZ', 33.4150, -111.8318, 700, 4, '$5/day', '24/7', 'garage', 'seed', 4.1),
('Fiesta Mall Lot', '1445 W Southern Ave, Mesa, AZ', 33.3916, -111.8558, 1200, 1, 'Free', '24/7', 'lot', 'seed', 3.5);

-- ── 36. KANSAS CITY, MO ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Power & Light Garage', '150 E 14th St, Kansas City, MO', 39.0985, -94.5826, 1000, 5, '$12/day', '24/7', 'garage', 'seed', 4.0),
('Crown Center Parking', '2450 Grand Blvd, Kansas City, MO', 39.0828, -94.5820, 1500, 4, '$10/day', '24/7', 'garage', 'seed', 3.9),
('Crossroads Lot', '2000 Baltimore Ave, Kansas City, MO', 39.0867, -94.5812, 150, 1, '$5/day', '6AM-11PM', 'lot', 'seed', 3.8),
('Country Club Plaza Garage', '4750 Broadway, Kansas City, MO', 39.0424, -94.5929, 2000, 5, 'Free', '24/7', 'garage', 'seed', 4.2),
('Westport Lot', '4000 Pennsylvania Ave, Kansas City, MO', 39.0562, -94.5948, 100, 1, '$3/hr', '24/7', 'lot', 'seed', 3.7);

-- ── 37. ATLANTA, GA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Centennial Park Garage', '265 Park Ave W NW, Atlanta, GA', 33.7622, -84.3933, 1500, 5, '$20/day', '24/7', 'garage', 'seed', 3.9),
('Ponce City Market Parking', '675 Ponce de Leon Ave NE, Atlanta, GA', 33.7726, -84.3651, 800, 4, '$10/day', '24/7', 'garage', 'seed', 4.1),
('Buckhead MARTA Garage', '3360 Peachtree Rd NE, Atlanta, GA', 33.8480, -84.3679, 600, 3, '$8/day', '24/7', 'garage', 'seed', 3.7),
('Krog Street Market Lot', '99 Krog St NE, Atlanta, GA', 33.7561, -84.3637, 200, 1, '$5/day', '24/7', 'lot', 'seed', 4.0),
('Atlantic Station Garage', '1380 Atlantic Dr NW, Atlanta, GA', 33.7921, -84.3948, 3000, 5, 'Free', '24/7', 'garage', 'seed', 4.2);

-- ── 38. OMAHA, NE ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Old Market Garage', '1100 Howard St, Omaha, NE', 41.2553, -95.9327, 700, 4, '$10/day', '24/7', 'garage', 'seed', 4.0),
('Schwab Park Lot', '1200 Mike Fahey St, Omaha, NE', 41.2510, -95.9270, 1000, 1, '$15/event', '24/7', 'lot', 'seed', 3.7),
('Midtown Crossing Parking', '3301 Farnam St, Omaha, NE', 41.2590, -95.9610, 500, 3, 'Free', '24/7', 'garage', 'seed', 4.1),
('Blackstone Lot', '3908 Farnam St, Omaha, NE', 41.2582, -95.9692, 100, 1, '$3/hr', '24/7', 'lot', 'seed', 3.9),
('Village Pointe Parking', '17305 Davenport St, Omaha, NE', 41.2612, -96.0995, 1800, 2, 'Free', '24/7', 'garage', 'seed', 4.0);

-- ── 39. COLORADO SPRINGS, CO ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown CS Garage', '215 N Tejon St, Colorado Springs, CO', 38.8359, -104.8214, 500, 4, '$8/day', '24/7', 'garage', 'seed', 3.9),
('Old Colorado City Lot', '2416 W Colorado Ave, Colorado Springs, CO', 38.8490, -104.8594, 100, 1, 'Free', '24/7', 'lot', 'seed', 4.0),
('Broadmoor Parking', '1 Lake Ave, Colorado Springs, CO', 38.7900, -104.8521, 800, 2, '$10/day', '24/7', 'garage', 'seed', 4.2),
('Chapel Hills Mall Parking', '1710 Briargate Blvd, Colorado Springs, CO', 38.9312, -104.7918, 2000, 2, 'Free', '24/7', 'garage', 'seed', 3.7),
('Olympic Center Lot', '1 Olympic Plaza, Colorado Springs, CO', 38.8477, -104.7983, 300, 1, 'Free', '6AM-6PM', 'lot', 'seed', 4.1);

-- ── 40. RALEIGH, NC ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Raleigh Garage', '215 S Blount St, Raleigh, NC', 35.7763, -78.6364, 800, 5, '$10/day', '24/7', 'garage', 'seed', 4.0),
('Warehouse District Lot', '501 W Hargett St, Raleigh, NC', 35.7782, -78.6449, 150, 1, '$3/hr', '6AM-12AM', 'lot', 'seed', 3.8),
('North Hills Parking', '4421 Six Forks Rd, Raleigh, NC', 35.8383, -78.6412, 1200, 3, 'Free', '24/7', 'garage', 'seed', 4.1),
('Glenwood South Lot', '500 Glenwood Ave, Raleigh, NC', 35.7836, -78.6465, 100, 1, '$5/evening', '24/7', 'lot', 'seed', 3.7),
('PNC Arena Lot', '1400 Edwards Mill Rd, Raleigh, NC', 35.8035, -78.7220, 8000, 1, '$20/event', '24/7', 'lot', 'seed', 3.6);

-- ── 41. MIAMI, FL ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Brickell City Centre Garage', '701 S Miami Ave, Miami, FL', 25.7652, -80.1924, 1500, 6, '$5/hr', '24/7', 'garage', 'seed', 4.0),
('South Beach Parking', '1661 Pennsylvania Ave, Miami Beach, FL', 25.7890, -80.1340, 600, 5, '$20/day', '24/7', 'garage', 'seed', 3.7),
('Wynwood Lot', '2520 NW 2nd Ave, Miami, FL', 25.7992, -80.1995, 200, 1, '$10/day', '24/7', 'lot', 'seed', 3.8),
('Coconut Grove Garage', '3015 Grand Ave, Miami, FL', 25.7283, -80.2414, 400, 4, '$8/day', '24/7', 'garage', 'seed', 4.1),
('Bayside Marketplace Parking', '401 Biscayne Blvd, Miami, FL', 25.7779, -80.1863, 1000, 3, '$20/day', '24/7', 'garage', 'seed', 3.9);

-- ── 42. VIRGINIA BEACH, VA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Oceanfront Garage', '2500 Atlantic Ave, Virginia Beach, VA', 36.8506, -75.9779, 800, 4, '$15/day', '24/7', 'garage', 'seed', 3.8),
('Town Center Parking', '4525 Main St, Virginia Beach, VA', 36.8401, -76.0933, 1200, 3, 'Free', '24/7', 'garage', 'seed', 4.1),
('VB Boardwalk Lot', '305 Atlantic Ave, Virginia Beach, VA', 36.8470, -75.9793, 500, 1, '$2/hr', '6AM-11PM', 'lot', 'seed', 3.9),
('Hilltop Parking', '1649 Laskin Rd, Virginia Beach, VA', 36.8539, -75.9930, 300, 1, 'Free', '24/7', 'lot', 'seed', 4.0),
('ViBe District Lot', '1801 Mediterranean Ave, Virginia Beach, VA', 36.8545, -75.9777, 100, 1, '$3/hr', '8AM-10PM', 'lot', 'seed', 3.7);

-- ── 43. LONG BEACH, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Pike Outlets Garage', '95 S Pine Ave, Long Beach, CA', 33.7645, -118.1926, 1000, 5, '$10/day', '24/7', 'garage', 'seed', 3.9),
('Convention Center Parking', '300 E Ocean Blvd, Long Beach, CA', 33.7614, -118.1856, 1500, 4, '$15/day', '24/7', 'garage', 'seed', 3.8),
('Belmont Shore Lot', '5300 E 2nd St, Long Beach, CA', 33.7601, -118.1283, 100, 1, '$2/hr', '8AM-10PM', 'lot', 'seed', 4.0),
('City Place Garage', '151 W 3rd St, Long Beach, CA', 33.7693, -118.1937, 800, 4, '$8/day', '24/7', 'garage', 'seed', 3.7),
('Alamitos Bay Lot', '230 Marina Dr, Long Beach, CA', 33.7545, -118.1167, 200, 1, 'Free', '6AM-10PM', 'lot', 'seed', 4.2);

-- ── 44. OAKLAND, CA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Jack London Square Garage', '111 Broadway, Oakland, CA', 37.7945, -122.2782, 600, 4, '$12/day', '24/7', 'garage', 'seed', 3.8),
('Uptown Oakland Garage', '2005 Telegraph Ave, Oakland, CA', 37.8105, -122.2680, 400, 3, '$10/day', '6AM-12AM', 'garage', 'seed', 3.9),
('Temescal Lot', '4930 Telegraph Ave, Oakland, CA', 37.8362, -122.2613, 80, 1, '$2/hr', '7AM-10PM', 'lot', 'seed', 4.0),
('Lake Merritt Lot', '568 Bellevue Ave, Oakland, CA', 37.8076, -122.2569, 150, 1, '$5/day', '6AM-10PM', 'lot', 'seed', 4.1),
('Rockridge BART Garage', '5660 College Ave, Oakland, CA', 37.8442, -122.2515, 500, 3, '$3/day', '24/7', 'garage', 'seed', 3.6);

-- ── 45. MINNEAPOLIS, MN ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Target Center Garage', '600 1st Ave N, Minneapolis, MN', 44.9794, -93.2766, 1200, 5, '$15/day', '24/7', 'garage', 'seed', 3.9),
('North Loop Lot', '212 N 2nd St, Minneapolis, MN', 44.9866, -93.2721, 200, 1, '$10/day', '24/7', 'lot', 'seed', 3.8),
('Uptown Parking', '1400 W Lake St, Minneapolis, MN', 44.9486, -93.2970, 300, 3, '$5/day', '24/7', 'garage', 'seed', 4.0),
('Mall of America Garage', '60 E Broadway, Bloomington, MN', 44.8547, -93.2422, 12000, 6, 'Free', '24/7', 'garage', 'seed', 4.1),
('Northeast Arts Lot', '2504 Central Ave NE, Minneapolis, MN', 45.0030, -93.2471, 80, 1, 'Free', '24/7', 'lot', 'seed', 3.7);

-- ── 46. TAMPA, FL ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Channelside Garage', '615 Channelside Dr, Tampa, FL', 27.9424, -82.4509, 800, 4, '$10/day', '24/7', 'garage', 'seed', 3.9),
('Ybor City Lot', '1600 E 8th Ave, Tampa, FL', 27.9610, -82.4366, 300, 1, '$5/day', '24/7', 'lot', 'seed', 3.7),
('Hyde Park Garage', '1602 W Snow Ave, Tampa, FL', 27.9383, -82.4728, 400, 3, '$8/day', '6AM-11PM', 'garage', 'seed', 4.1),
('Riverwalk Lot', '600 N Ashley Dr, Tampa, FL', 27.9514, -82.4631, 200, 1, '$3/hr', '6AM-12AM', 'lot', 'seed', 3.8),
('International Plaza Parking', '2223 N Westshore Blvd, Tampa, FL', 27.9619, -82.5223, 3000, 4, 'Free', '24/7', 'garage', 'seed', 4.0);

-- ── 47. TULSA, OK ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('BOK Center Garage', '200 S Denver Ave, Tulsa, OK', 36.1519, -95.9946, 1000, 4, '$10/event', '24/7', 'garage', 'seed', 3.8),
('Blue Dome District Lot', '302 E 2nd St, Tulsa, OK', 36.1557, -95.9880, 150, 1, '$5/day', '24/7', 'lot', 'seed', 3.9),
('Brookside Lot', '3324 S Peoria Ave, Tulsa, OK', 36.1132, -95.9796, 80, 1, 'Free', '24/7', 'lot', 'seed', 4.0),
('Cherry Street Lot', '1502 E 15th St, Tulsa, OK', 36.1416, -95.9756, 100, 1, '$2/hr', '8AM-10PM', 'lot', 'seed', 3.7),
('Gathering Place Parking', '2650 S John Williams Way, Tulsa, OK', 36.1368, -95.9844, 800, 2, 'Free', '24/7', 'garage', 'seed', 4.3);

-- ── 48. ARLINGTON, TX ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('AT&T Stadium Lot', '1 AT&T Way, Arlington, TX', 32.7473, -97.0945, 10000, 1, '$30/event', '24/7', 'lot', 'seed', 3.6),
('Globe Life Field Parking', '734 Stadium Dr, Arlington, TX', 32.7471, -97.0829, 5000, 2, '$25/event', '24/7', 'garage', 'seed', 3.8),
('Downtown Arlington Lot', '101 W Abram St, Arlington, TX', 32.7357, -97.1081, 200, 1, '$3/hr', '6AM-10PM', 'lot', 'seed', 3.9),
('Lincoln Square Parking', '220 Lincoln Square, Arlington, TX', 32.7361, -97.1089, 600, 3, '$5/day', '24/7', 'garage', 'seed', 4.0),
('UTA Garage', '600 S Center St, Arlington, TX', 32.7293, -97.1132, 1200, 5, '$5/day', '24/7', 'garage', 'seed', 3.7);

-- ── 49. NEW ORLEANS, LA ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('French Quarter Garage', '610 Iberville St, New Orleans, LA', 29.9548, -90.0659, 700, 5, '$30/day', '24/7', 'garage', 'seed', 3.8),
('Superdome Parking', '1500 Sugar Bowl Dr, New Orleans, LA', 29.9508, -90.0812, 5000, 2, '$20/event', '24/7', 'garage', 'seed', 3.7),
('Magazine Street Lot', '3701 Magazine St, New Orleans, LA', 29.9261, -90.0927, 100, 1, '$5/day', '24/7', 'lot', 'seed', 4.0),
('Warehouse District Garage', '930 Poydras St, New Orleans, LA', 29.9479, -90.0722, 800, 4, '$20/day', '24/7', 'garage', 'seed', 3.9),
('Frenchmen St Lot', '501 Frenchmen St, New Orleans, LA', 29.9619, -90.0564, 80, 1, '$10/evening', '24/7', 'lot', 'seed', 4.1);

-- ── 50. WICHITA, KS ──
INSERT INTO public.garages (name, address, lat, lng, total_spots, levels, rate, hours, type, source, rating) VALUES
('Downtown Wichita Garage', '100 S Main St, Wichita, KS', 37.6872, -97.3301, 600, 4, '$5/day', '24/7', 'garage', 'seed', 3.9),
('Old Town Lot', '435 E Douglas Ave, Wichita, KS', 37.6857, -97.3263, 200, 1, '$3/hr', '6AM-11PM', 'lot', 'seed', 3.8),
('Intrust Bank Arena Parking', '500 E Waterman St, Wichita, KS', 37.6889, -97.3255, 1200, 2, '$10/event', '24/7', 'garage', 'seed', 3.7),
('Delano District Lot', '618 W Douglas Ave, Wichita, KS', 37.6857, -97.3441, 80, 1, 'Free', '24/7', 'lot', 'seed', 4.1),
('Bradley Fair Parking', '2000 N Rock Rd, Wichita, KS', 37.7103, -97.2792, 1000, 2, 'Free', '24/7', 'garage', 'seed', 4.0);

