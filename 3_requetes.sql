USE ctfdb;

SELECT 'PARTICIPANT' AS table_name, COUNT(*) AS nb FROM PARTICIPANT
UNION ALL SELECT 'EQUIPE', COUNT(*) FROM EQUIPE
UNION ALL SELECT 'ADHESION', COUNT(*) FROM ADHESION
UNION ALL SELECT 'S_INSCRIT', COUNT(*) FROM S_INSCRIT
UNION ALL SELECT 'EPREUVE', COUNT(*) FROM EPREUVE
UNION ALL SELECT 'INDICE', COUNT(*) FROM INDICE
UNION ALL SELECT 'DEBLOQUE', COUNT(*) FROM DEBLOQUE
UNION ALL SELECT 'SOUMISSION', COUNT(*) FROM SOUMISSION;

SELECT s.id_soumission, s.date_heure, e.date_heure_debut, e.date_heure_fin
FROM SOUMISSION s
JOIN EPREUVE ep ON ep.id_epreuve = s.id_epreuve
JOIN EVENEMENT e ON e.id_evenement = ep.id_evenement
WHERE s.date_heure NOT BETWEEN e.date_heure_debut AND e.date_heure_fin;

SELECT s.id_soumission, s.id_equipe, ep.id_evenement
FROM SOUMISSION s
JOIN EPREUVE ep ON ep.id_epreuve = s.id_epreuve
LEFT JOIN S_INSCRIT si
  ON si.id_equipe = s.id_equipe AND si.id_evenement = ep.id_evenement
WHERE si.id_equipe IS NULL;