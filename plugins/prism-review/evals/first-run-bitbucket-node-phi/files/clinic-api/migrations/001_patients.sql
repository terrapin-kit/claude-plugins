CREATE TABLE patients (
  id BIGSERIAL PRIMARY KEY,
  mrn TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  dob DATE NOT NULL,
  phone TEXT
);

CREATE TABLE encounters (
  id BIGSERIAL PRIMARY KEY,
  patient_id BIGINT NOT NULL REFERENCES patients (id),
  icd10_code TEXT NOT NULL,
  diagnosis_note TEXT,
  seen_at TIMESTAMPTZ NOT NULL
);
