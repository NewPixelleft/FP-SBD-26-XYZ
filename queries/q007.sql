WITH pemakaian AS (
    SELECT o.id_obat,
           o.nama_obat,
           o.golongan,
           o.stok,
           SUM(dr.jumlah) AS total_diresepkan,
           COUNT(DISTINCT pd.id_pasien) AS jumlah_pasien
    FROM detail_resep dr
    JOIN obat o ON dr.id_obat = o.id_obat
    JOIN resep r ON dr.id_resep = r.id_resep
    JOIN perawatan pr ON r.id_perawatan = pr.id_perawatan
    JOIN pendaftaran pd ON pr.id_pendaftaran = pd.id_pendaftaran
    GROUP BY o.id_obat, o.nama_obat, o.golongan, o.stok
),
total_golongan AS (
    SELECT golongan,
           SUM(total_diresepkan) AS total_golongan
    FROM pemakaian
    GROUP BY golongan
)
SELECT p.golongan,
       p.nama_obat,
       p.stok,
       p.total_diresepkan,
       p.jumlah_pasien,
       ROUND(100.0 * p.total_diresepkan / tg.total_golongan, 1)
           AS persen_kontribusi,
       CASE
           WHEN p.stok < p.total_diresepkan THEN 'KRITIS'
           WHEN p.stok < p.total_diresepkan * 1.5 THEN 'WASPADA'
           ELSE 'AMAN'
       END AS status_stok
FROM pemakaian p
JOIN total_golongan tg ON p.golongan = tg.golongan
ORDER BY p.golongan, p.total_diresepkan DESC;

