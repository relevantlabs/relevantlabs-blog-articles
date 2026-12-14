CREATE SCHEMA IF NOT EXISTS staging;
CREATE TABLE IF NOT EXISTS staging.popular_baby_names_jobs (
  job_id UUID DEFAULT uuidv7() PRIMARY KEY,
  job_url TEXT NOT NULL,
  job_header TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS staging.popular_baby_names (
  job_id UUID NOT NULL
    REFERENCES staging.popular_baby_names_jobs (job_id),
  birth_year TEXT NULL,
  sex TEXT NULL,
  baby_name TEXT NULL,
  total_count TEXT NULL
);