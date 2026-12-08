SELECT 
    t.nama_tenaga, 
    t.spesialisasi,
    COUNT(DISTINCT pw.id_pendaftaran) 
    AS jumlah_kunjungan
FROM tenaga_medis t
JOIN perawatan pw ON pw.id_tenaga = t.id_tenaga
WHERE t.posisi = 'Dokter'
GROUP BY t.id_tenaga, t.nama_tenaga, t.spesialisasi
HAVING COUNT(DISTINCT pw.id_pendaftaran) > (
    SELECT 
        AVG(x.jml)
    FROM (
        SELECT 
            COUNT(DISTINCT pw2.id_pendaftaran) AS jml
        FROM perawatan pw2
        JOIN tenaga_medis t2 ON t2.id_tenaga = pw2.id_tenaga
        WHERE t2.posisi = 'Dokter'
        GROUP BY pw2.id_tenaga
    ) x
)
ORDER BY jumlah_kunjungan DESC, t.nama_tenaga ASC;