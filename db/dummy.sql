-- run these statements to populate the database with dummy data

-- TRUNCATE

-- TRUNCATE TABLE appointments;



-- SALESPEOPLE

INSERT INTO 
    salespeople 
(
    firstname,
    lastname
)
VALUES
('Giuseppe', 'Tavella'),
('John', 'Doe'),
('Eleonor', 'Vinci');


-- OUTBOUNDS

INSERT INTO 
    outbounds 
(
    firstname,
    lastname
)
VALUES
('Maria', 'Lorenz'),
('Philip', 'Connor');


-- APPOINTMENTS


INSERT INTO 
    appointments
(
    outbound_id,
    salesperson_id,
    appt_phase,
    customer_phone,
    appt_type,
    appt_date,
    appt_time,
    interested_research,
    interested_mgmt,
    interested_info
)
VALUES
(1, 1, '1', '3519621756', 'physical', '2026-02-20', '13:45', true, true, false),
(1, 2, '1', '3519621757', 'physical', '2026-02-19', '09:00', true, true, false)
;
