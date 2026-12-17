-- Synthetic data for a fresh local database. All identities and records are invented.
START TRANSACTION;

INSERT INTO companies (company_id, company_name, contact_number, address) VALUES
    (1, 'Example City Transit', '000-000-0000', 'Demo Depot, Dhaka');

INSERT INTO stops (stop_id, stop_name, location, latitude, longitude) VALUES
    (1, 'Demo North Gate', 'Dhaka demo area', 23.8100000, 90.4100000),
    (2, 'Demo Civic Square', 'Dhaka demo area', 23.8000000, 90.4050000),
    (3, 'Demo South Terminal', 'Dhaka demo area', 23.7900000, 90.4000000);

INSERT INTO routes (route_id, route_name, route_number) VALUES
    (1, 'Demo North Gate to Demo South Terminal', 'DEMO-01');

INSERT INTO route_stops (route_id, stop_id, stop_sequence, distance_from_previous) VALUES
    (1, 1, 1, 0.00),
    (1, 2, 2, 1.40),
    (1, 3, 3, 1.60);

INSERT INTO transport (transport_id, transport_type, transport_number, capacity, company_id) VALUES
    (1, 'BUS', 'DEMO-BUS-01', 40, 1);

INSERT INTO served_by (route_id, transport_id) VALUES (1, 1);

INSERT INTO fares (transport_type, standard_fare, student_fare, origin_stop_id, destination_stop_id) VALUES
    ('BUS', 15.00, 8.00, 1, 2),
    ('BUS', 25.00, 13.00, 1, 3),
    ('BUS', 25.00, 13.00, 3, 1);

-- The exclamation mark is a non-hash marker. The API rejects login for this fixture.
INSERT INTO users (user_id, name, email, phone, password_hash) VALUES
    (1, 'Sample Rider', 'sample-rider@example.invalid', '000-000-0001', '!');

INSERT INTO fare_logs (amount_paid, transport_type, origin_stop_id, destination_stop_id, user_id) VALUES
    (25.00, 'BUS', 1, 3, 1),
    (30.00, 'BUS', 1, 3, 1);

INSERT INTO forum_posts (post_id, title, description, user_id) VALUES
    (1, 'Finding Demo North Gate', 'Where does the demo route start?', 1);

INSERT INTO forum_replies (reply_text, post_id, user_id) VALUES
    ('Demo North Gate is the first stop on DEMO-01.', 1, 1);

INSERT INTO feedback (comment, feedback_type, rating_value, complaint_category, status, user_id, route_id) VALUES
    ('The demo stop order was easy to follow.', 'RATING', 4, NULL, NULL, 1, 1),
    ('The sample paid fare was higher than the listed fare.', 'COMPLAINT', NULL, 'Overcharging', 'SUBMITTED', 1, 1);

COMMIT;
