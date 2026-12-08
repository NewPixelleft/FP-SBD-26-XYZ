WITH tunggu AS (
    SELECT pd.alasan,
           COALESCE(tm.spesialisasi, 'Umum') AS spesialisasi,
           COUNT(pd.id_pendaftaran) AS jumlah_pendaftaran,
           COUNT(DISTINCT pd.id_pasien) AS jumlah_pasien,
           AVG(pr.waktu_mulai - pd.tanggal_daftar) AS rata_tunggu,
           MAX(pr.waktu_mulai - pd.tanggal_daftar) AS tunggu_terlama
    FROM pendaftaran pd
    JOIN perawatan pr ON pr.id_pendaftaran = pd.id_pendaftaran
    JOIN tenaga_medis tm ON pr.id_tenaga = tm.id_tenaga
    WHERE pr.waktu_mulai >= pd.tanggal_daftar
    GROUP BY pd.alasan, COALESCE(tm.spesialisasi, 'Umum')
),
rata_klinik AS (
    SELECT AVG(pr.waktu_mulai - pd.tanggal_daftar) AS rata_tunggu_klinik,
           COUNT(pd.id_pendaftaran) AS total_pendaftaran
    FROM pendaftaran pd
    JOIN perawatan pr ON pr.id_pendaftaran = pd.id_pendaftaran
    WHERE pr.waktu_mulai >= pd.tanggal_daftar
)
SELECT t.alasan,
       t.spesialisasi,
       t.jumlah_pendaftaran,
       t.jumlah_pasien,
       t.rata_tunggu,
       t.tunggu_terlama,
       ROUND(100.0 * t.jumlah_pendaftaran / rk.total_pendaftaran, 1)
           AS persen_kontribusi,
       CASE
           WHEN t.rata_tunggu > rk.rata_tunggu_klinik THEN 'ANTREAN PANJANG'
           ELSE 'NORMAL'
       END AS status_antrean
FROM tunggu t
CROSS JOIN rata_klinik rk
ORDER BY t.rata_tunggu DESC;
