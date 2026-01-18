-- Active: 1768687461481@@ep-shiny-silence-agkpemvi-pooler.c-2.eu-central-1.aws.neon.tech@5432@neondb@public

-- WARNING: running this file will COMPLETELY delete the database,
-- and then re-create it from scratch


-- DROP
-- the order of drop statements must be respected
-- because of parent-child relationships, so child tables
-- must be deleted first
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS salespeople;
DROP TABLE IF EXISTS outbounds;

DROP TYPE IF EXISTS appt_phase;
DROP TYPE IF EXISTS appt_type;
DROP TYPE IF EXISTS appt_outcome;

 


-- TYPES


CREATE TYPE appt_phase AS ENUM (
  '1', '2', '3', 'other', 'closing'
);


CREATE TYPE appt_type AS ENUM (
  'phone', 'physical'
);



CREATE TYPE appt_outcome AS ENUM (
  'pending',
  'interested',
  'not interested',
  'given general info',
  'rescheduled',
  'recall',
  'no show',
  'pre-contract signature',
  'contract signature',
  'sent quote'
);

-- APPOINTMENTS



CREATE TABLE appointments (
  id INT NOT NULL,

  outbound_id INT NOT NULL,
  salesperson_id INT NOT NULL,

  appt_phase appt_phase NOT NULL,

  customer_phone VARCHAR(10) NOT NULL,

  appt_type appt_type NOT NULL,

  appt_date DATE NOT NULL,
  appt_time TIME NOT NULL,

  interested_research BOOLEAN NOT NULL,
  interested_mgmt BOOLEAN NOT NULL,
  interested_info BOOLEAN NOT NULL,

  date_appt_taken DATE NOT NULL DEFAULT CURRENT_DATE,

  appt_duration INT NOT NULL DEFAULT 60,

  outcome appt_outcome NOT NULL DEFAULT 'pending',

  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE salespeople (
  id INT NOT NULL,
  firstname VARCHAR(100) NOT NULL,
  lastname VARCHAR(100) NOT NULL
);


CREATE TABLE outbounds (
  id INT NOT NULL,
  firstname VARCHAR(100) NOT NULL,
  lastname VARCHAR(100) NOT NULL
);


-- AUTO-INCREMENTING COLUMNS

ALTER TABLE appointments
  ALTER COLUMN id
  ADD GENERATED ALWAYS AS IDENTITY;


ALTER TABLE salespeople
  ALTER COLUMN id
  ADD GENERATED ALWAYS AS IDENTITY;


ALTER TABLE outbounds
  ALTER COLUMN id
  ADD GENERATED ALWAYS AS IDENTITY;


-- PRIMARY KEYS

ALTER TABLE appointments
  ADD PRIMARY KEY(id)

ALTER TABLE salespeople
  ADD PRIMARY KEY(id)

ALTER TABLE outbounds
  ADD PRIMARY KEY(id)



-- FOREIGN KEYS

ALTER TABLE appointments 
    ADD CONSTRAINT appointments_outbound_id_foreign 
    FOREIGN KEY(outbound_id) 
    REFERENCES outbounds(id) 

ALTER TABLE appointments 
    ADD CONSTRAINT appointments_salesperson_id_foreign 
    FOREIGN KEY(salesperson_id) 
    REFERENCES salespeople(id) 



 