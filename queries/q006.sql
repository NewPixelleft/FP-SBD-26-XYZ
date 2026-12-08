WITH tindakan_kunjungan AS (
    SELECT 
        pw.id_pendaftaran, 
        SUM(dt.jumlah) AS total_tindakan
    FROM perawatan pw
    JOIN detail_tindakan dt ON dt.id_perawatan = pw.id_perawatan
    GROUP BY pw.id_pendaftaran
),
obat_kunjungan AS (
    SELECT 
        pw.id_pendaftaran, 
        SUM(dr.jumlah) AS total_obat
    FROM perawatan pw
    JOIN resep r ON r.id_perawatan = pw.id_perawatan
    JOIN detail_resep dr ON dr.id_resep = r.id_resep
    GROUP BY pw.id_pendaftaran
),
rekap AS (
    SELECT 
        p.id_pendaftaran, 
        ps.nama_pasien, 
        p.alasan,
        COALESCE(tk.total_tindakan, 0) AS total_tindakan,
        COALESCE(ok.total_obat, 0)     AS total_obat
    FROM pendaftaran p
    JOIN pasien ps ON ps.id_pasien = p.id_pasien
    LEFT JOIN tindakan_kunjungan tk ON tk.id_pendaftaran = p.id_pendaftaran
    LEFT JOIN obat_kunjungan ok     ON ok.id_pendaftaran = p.id_pendaftaran
    WHERE p.status_pendaftaran = 'Selesai'
)
SELECT 
    id_pendaftaran, 
    nama_pasien, 
    alasan, 
    total_tindakan, 
    total_obat,
    CASE
        WHEN total_tindakan >= 2 * (SELECT AVG(total_tindakan) FROM rekap) THEN 'Berat'
        WHEN total_tindakan >=     (SELECT AVG(total_tindakan) FROM rekap) THEN 'Sedang'
        ELSE 'Ringan'
    END AS kategori_penanganan
FROM rekap
WHERE alasan IN ('Gawat Darurat', 'Rawat Inap')
ORDER BY total_tindakan DESC, id_pendaftaran ASC;