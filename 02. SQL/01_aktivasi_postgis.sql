-- =============================================================================
-- 01_aktivasi_postgis.sql
-- Aktivasi ekstensi PostGIS (dan pgRouting opsional) pada database geomedis_surabaya
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS postgis;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'pgrouting') THEN
        CREATE EXTENSION IF NOT EXISTS pgrouting;
    ELSE
        RAISE NOTICE 'Ekstensi pgrouting tidak tersedia (opsional) — dilewati.';
    END IF;
END $$;

-- Verifikasi versi terpasang
SELECT PostGIS_Full_Version();
