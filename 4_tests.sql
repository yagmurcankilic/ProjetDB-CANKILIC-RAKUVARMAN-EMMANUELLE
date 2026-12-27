USE ctfdb;

WITH validations_equipe AS (
    SELECT
        ep.id_evenement,
        s.id_equipe,
        s.id_epreuve,
        ep.points,
        MIN(s.date_heure) AS premiere_validation
    FROM SOUMISSION s
    JOIN EPREUVE ep ON ep.id_epreuve = s.id_epreuve
    WHERE s.resultat = 'valide'
    GROUP BY ep.id_evenement, s.id_equipe, s.id_epreuve, ep.points
),
pts_epreuves AS (
    SELECT
        id_evenement,
        id_equipe,
        SUM(points) AS total_points,
        MAX(premiere_validation) AS derniere_validation
    FROM validations_equipe
    GROUP BY id_evenement, id_equipe
),
cout_indices AS (
    SELECT
        ep.id_evenement,
        d.id_equipe,
        SUM(i.cout_points) AS total_cout_indices
    FROM DEBLOQUE d
    JOIN INDICE i ON i.id_indice = d.id_indice
    JOIN EPREUVE ep ON ep.id_epreuve = i.id_epreuve
    GROUP BY ep.id_evenement, d.id_equipe
)
SELECT
    eq.nom_equipe,
    COALESCE(pe.total_points, 0) AS points_epreuves,
    COALESCE(ci.total_cout_indices, 0) AS cout_indices,
    COALESCE(pe.total_points, 0) - COALESCE(ci.total_cout_indices, 0) AS score_final,
    pe.derniere_validation
FROM S_INSCRIT si
JOIN EQUIPE eq ON eq.id_equipe = si.id_equipe
LEFT JOIN pts_epreuves pe
    ON pe.id_evenement = si.id_evenement AND pe.id_equipe = si.id_equipe
LEFT JOIN cout_indices ci
    ON ci.id_evenement = si.id_evenement AND ci.id_equipe = si.id_equipe
WHERE si.id_evenement = 100
  AND si.date_disqualification IS NULL
ORDER BY
    score_final DESC,
    pe.derniere_validation ASC;

SELECT
    d.nom_domaine,
    ep.titre,
    COUNT(DISTINCT s.id_equipe) AS nb_equipes_validees
FROM DOMAINE d
JOIN EPREUVE ep ON ep.id_domaine = d.id_domaine
LEFT JOIN SOUMISSION s
    ON s.id_epreuve = ep.id_epreuve AND s.resultat = 'valide'
GROUP BY d.id_domaine, d.nom_domaine, ep.id_epreuve, ep.titre
ORDER BY nb_equipes_validees DESC, ep.titre ASC;

SELECT
    ep.id_epreuve,
    ep.titre,
    COUNT(s.id_soumission) AS total_soumissions,
    SUM(CASE WHEN s.resultat = 'valide' THEN 1 ELSE 0 END) AS nb_valides,
    ROUND(
        100.0 * SUM(CASE WHEN s.resultat = 'valide' THEN 1 ELSE 0 END) / NULLIF(COUNT(s.id_soumission), 0),
        2
    ) AS taux_reussite_pct
FROM EPREUVE ep
LEFT JOIN SOUMISSION s ON s.id_epreuve = ep.id_epreuve
GROUP BY ep.id_epreuve, ep.titre
ORDER BY ep.id_epreuve;