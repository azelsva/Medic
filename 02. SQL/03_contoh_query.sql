-- =============================================================================
-- 03_contoh_query.sql
-- Query analitik spasial PostGIS (EPSG:32749 untuk jarak/luas, 4326 untuk peta web)
-- =============================================================================

-- 1. Hitung Luas Kecamatan (Ha) & Jumlah RS per Kecamatan (ST_Intersects + ST_Area)
SELECT
    k.kode_kecamatan,
    k.nama_kecamatan,
    ROUND((ST_Area(k.geom) / 10000.0)::numeric, 2) AS luas_ha,
    COUNT(r.id) AS jumlah_faskes
FROM wilayah_kecamatan k
LEFT JOIN rumah_sakit r
    ON ST_Intersects(k.geom, r.geom)
GROUP BY k.id, k.kode_kecamatan, k.nama_kecamatan
ORDER BY jumlah_faskes ASC, k.nama_kecamatan ASC;

-- 2. Cari Rumah Sakit dalam Radius 5000 m dari Titik Kejadian (ST_DWithin + GiST)
SELECT
    r.kode_rs,
    r.nama_rs,
    r.tipe_rs,
    ROUND(ST_Distance(r.geom, ST_Transform(ST_SetSRID(ST_MakePoint(112.7521, -7.2575), 4326), 32749))::numeric, 1) AS jarak_m,
    ST_AsGeoJSON(ST_Transform(r.geom, 4326)) AS geom_4326
FROM rumah_sakit r
WHERE ST_DWithin(
    r.geom,
    ST_Transform(ST_SetSRID(ST_MakePoint(112.7521, -7.2575), 4326), 32749),
    5000.0
)
ORDER BY jarak_m ASC;

-- 3. Validasi SRID, Geometri & Indeks Spasial (EXPLAIN ANALYZE)
SELECT f_table_name, srid, type FROM geometry_columns WHERE f_table_schema = 'public';
SELECT
    (SELECT COUNT(*) FROM wilayah_kecamatan WHERE NOT ST_IsValid(geom)) AS invalid_kecamatan,
    (SELECT COUNT(*) FROM jaringan_jalan WHERE NOT ST_IsValid(geom)) AS invalid_jalan,
    (SELECT COUNT(*) FROM rumah_sakit WHERE ST_SRID(geom) <> 32749) AS srid_salah_rs,
    (SELECT COUNT(*) FROM rumah_sakit WHERE kecamatan_id IS NULL) AS rs_tanpa_kecamatan;
EXPLAIN ANALYZE
SELECT nama_rs FROM rumah_sakit
WHERE ST_DWithin(geom, ST_Transform(ST_SetSRID(ST_MakePoint(112.7521, -7.2575), 4326), 32749), 3000.0);
