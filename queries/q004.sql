SELECT
    o.golongan,
    COUNT(DISTINCT o.id_obat) AS total_jenis_obat,
    COUNT(DISTINCT dr.id_resep) AS total_resep,
    SUM(dr.jumlah) AS total_obat_diresepkan
FROM obat o
JOIN detail_resep dr
    ON o.id_obat = dr.id_obat
JOIN resep r
    ON dr.id_resep = r.id_resep
GROUP BY o.golongan
HAVING SUM(dr.jumlah) > 20
ORDER BY total_obat_diresepkan DESC;
