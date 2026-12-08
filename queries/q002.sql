WITH
perawatanDemam AS (
    SELECT *
    FROM perawatan
    WHERE suhu_tubuh > 37.5
),
 
pasienDemam AS (
    SELECT DISTINCT
        ps.id_pasien,
        ps.nama_pasien
    FROM perawatanDemam pd
    JOIN pendaftaran regist
        ON pd.id_pendaftaran = regist.id_pendaftaran
    JOIN pasien ps
        ON regist.id_pasien = ps.id_pasien
),
 
pasienIGDICU AS 
(	
SELECT DISTINCT pdd.id_pasien FROM pasienDemam pdd
JOIN pendaftaran regist
ON pdd.id_pasien = regist.id_pasien
JOIN perawatanDemam care
ON care.id_pendaftaran = regist.id_pendaftaran
WHERE care.id_ruangan IN (SELECT id_ruangan FROM ruangan WHERE jenis_ruangan = 'IGD' OR jenis_ruangan = 'ICU')
),
 
jumlahPerawatan AS (
    SELECT
        regist.id_pasien,
        COUNT(*) AS jumlah
    FROM perawatanDemam prd
    JOIN pendaftaran regist
        ON prd.id_pendaftaran = regist.id_pendaftaran
    GROUP BY regist.id_pasien
)
 
-- avgper AS (SELECT AVG())
SELECT 
pdd.nama_pasien,
CASE 
WHEN pdd.id_pasien IN (SELECT * FROM pasienIGDICU) THEN 'SEVERE AKUT'
WHEN jpr.jumlah > (SELECT AVG(jumlah) FROM jumlahPerawatan) THEN 'SEVERE'
END AS STATUS
FROM pasienDemam pdd 
JOIN jumlahPerawatan jpr	
ON jpr.id_pasien = pdd.id_pasien
WHERE
    pdd.id_pasien IN (
        SELECT id_pasien FROM pasienIGDICU
    )
    OR jpr.jumlah > (SELECT AVG(jumlah) FROM jumlahPerawatan)
ORDER BY STATUS DESC, pdd.nama_pasien ASC;


