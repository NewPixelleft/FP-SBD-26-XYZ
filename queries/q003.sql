SELECT
    tm.id_tenaga,
    tm.nama_tenaga,
    tm.spesialisasi,
    COUNT(DISTINCT pd.id_pasien) AS total_pasien
FROM tenaga_medis tm
JOIN perawatan pr
    ON tm.id_tenaga = pr.id_tenaga
JOIN pendaftaran pd
    ON pr.id_pendaftaran = pd.id_pendaftaran
GROUP BY
    tm.id_tenaga,
    tm.nama_tenaga,
    tm.spesialisasi
HAVING COUNT(DISTINCT pd.id_pasien) > 5
ORDER BY total_pasien DESC;
