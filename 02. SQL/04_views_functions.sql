-- =============================================================================
-- 04_views_functions.sql
-- Fungsi SQL Tersimpan untuk Pertanyaan Spasial Kelompok (Panduan Minggu 13)
-- =============================================================================

-- Pertanyaan 1: Kecamatan mana yang mengalami ketimpangan akses Rumah Sakit?
CREATE OR REPLACE FUNCTION fn_disparity_kecamatan()
RETURNS TABLE (
    kode_kecamatan VARCHAR,
    nama_kecamatan VARCHAR,
    luas_ha DOUBLE PRECISION,
    jumlah_faskes BIGINT,
    status_zona TEXT,
    zone_color TEXT
)
LANGUAGE sql STABLE AS $$
    SELECT
        k.kode_kecamatan,
        k.nama_kecamatan,
        ROUND((ST_Area(k.geom) / 10000.0)::numeric, 2)::double precision AS luas_ha,
        COUNT(r.id) AS jumlah_faskes,
        CASE
            WHEN COUNT(r.id) >= 2 THEN 'Aman'
            WHEN COUNT(r.id) = 1 THEN 'Risiko Sedang'
            ELSE 'Risiko Tinggi'
        END AS status_zona,
        CASE
            WHEN COUNT(r.id) >= 2 THEN '#16A34A'
            WHEN COUNT(r.id) = 1 THEN '#EAB308'
            ELSE '#DC2626'
        END AS zone_color
    FROM wilayah_kecamatan k
    LEFT JOIN rumah_sakit r ON ST_Intersects(k.geom, r.geom)
    GROUP BY k.id, k.kode_kecamatan, k.nama_kecamatan
    ORDER BY jumlah_faskes ASC, k.nama_kecamatan ASC;
$$;

-- Pertanyaan 2: Rumah sakit mana saja yang berada dalam radius tertentu (meter)?
CREATE OR REPLACE FUNCTION fn_rs_dalam_radius(
    p_lon DOUBLE PRECISION,
    p_lat DOUBLE PRECISION,
    p_radius_m DOUBLE PRECISION
)
RETURNS TABLE (
    kode_rs VARCHAR,
    nama_rs VARCHAR,
    tipe_rs VARCHAR,
    alamat TEXT,
    telepon VARCHAR,
    jarak_m DOUBLE PRECISION,
    geom_4326 GEOMETRY(Point, 4326)
)
LANGUAGE sql STABLE AS $$
    SELECT
        r.kode_rs,
        r.nama_rs,
        r.tipe_rs,
        r.alamat,
        r.telepon,
        ROUND(ST_Distance(r.geom, ST_Transform(ST_SetSRID(ST_MakePoint(p_lon, p_lat), 4326), 32749))::numeric, 1)::double precision AS jarak_m,
        ST_Transform(r.geom, 4326) AS geom_4326
    FROM rumah_sakit r
    WHERE ST_DWithin(
        r.geom,
        ST_Transform(ST_SetSRID(ST_MakePoint(p_lon, p_lat), 4326), 32749),
        p_radius_m
    )
    ORDER BY jarak_m ASC;
$$;

-- Pertanyaan 3: Titik bottleneck rel KA mana yang berada di sekitar lokasi/koridor?
CREATE OR REPLACE FUNCTION fn_bottleneck_sekitar_titik(
    p_lon DOUBLE PRECISION,
    p_lat DOUBLE PRECISION,
    p_radius_m DOUBLE PRECISION
)
RETURNS TABLE (
    kode_bottleneck VARCHAR,
    nama_lokasi VARCHAR,
    kecamatan VARCHAR,
    delay_menit DOUBLE PRECISION,
    jarak_m DOUBLE PRECISION
)
LANGUAGE sql STABLE AS $$
    SELECT
        b.kode_bottleneck,
        b.nama_lokasi,
        b.kecamatan,
        b.delay_menit,
        ROUND(ST_Distance(b.geom, ST_Transform(ST_SetSRID(ST_MakePoint(p_lon, p_lat), 4326), 32749))::numeric, 1)::double precision AS jarak_m
    FROM titik_bottleneck b
    WHERE ST_DWithin(
        b.geom,
        ST_Transform(ST_SetSRID(ST_MakePoint(p_lon, p_lat), 4326), 32749),
        p_radius_m
    )
    ORDER BY jarak_m ASC;
$$;

-- View ringkasan ketimpangan akses RS per kecamatan (tampil di folder Views DB Explorer)
CREATE OR REPLACE VIEW v_disparity_kecamatan AS
SELECT * FROM fn_disparity_kecamatan();
