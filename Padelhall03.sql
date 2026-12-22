USE Padelhall;
GO

-- Fråga 1: Vilka bokningar finns på en viss bana i dag, med tid och namnet på den som bokat?
SELECT
    b.BokningID,
    ba.Bannummer,
    b.Starttid,
    b.LangdMinuter,
    m.Fornamn + ' ' + m.Efternamn AS BokadAv
FROM Bokning AS b
INNER JOIN Bana AS ba ON b.BanaID = ba.BanaID
INNER JOIN Medlem AS m ON b.BokadAvMedlemID = m.MedlemID
WHERE ba.Bannummer = 1
  AND b.AvbokadTidpunkt IS NULL
  AND CAST(b.Starttid AS DATE) = CAST(GETDATE() AS DATE)
ORDER BY b.Starttid;

-- Fråga 2: Visa alla spelare i en viss bokning – både den som bokat och medspelarna.
SELECT
    b.BokningID,
    m.MedlemID,
    m.Fornamn + ' ' + m.Efternamn AS Spelare,
    'Bokare' AS Roll
FROM Bokning AS b
INNER JOIN Medlem AS m ON b.BokadAvMedlemID = m.MedlemID
WHERE b.BokningID = 1

UNION

SELECT
    bm.BokningID,
    m.MedlemID,
    m.Fornamn + ' ' + m.Efternamn AS Spelare,
    'Medspelare' AS Roll
FROM BokningMedspelare AS bm
INNER JOIN Medlem AS m ON bm.MedlemID = m.MedlemID
WHERE bm.BokningID = 1
ORDER BY Roll, Spelare;

-- Fråga 3: Vilka gruppträningar är fullbokade?
SELECT
    gt.GrupptraningID,
    gt.Starttid,
    t.Fornamn + ' ' + t.Efternamn AS Tranare,
    ba.Bannummer,
    gt.MaxDeltagare,
    COUNT(gta.MedlemID) AS AntalAnmalda
FROM Grupptraning AS gt
INNER JOIN Tranare AS t ON gt.TranareID = t.TranareID
INNER JOIN Bana AS ba ON gt.BanaID = ba.BanaID
LEFT JOIN GrupptraningAnmalan AS gta ON gt.GrupptraningID = gta.GrupptraningID
GROUP BY
    gt.GrupptraningID,
    gt.Starttid,
    t.Fornamn,
    t.Efternamn,
    ba.Bannummer,
    gt.MaxDeltagare
HAVING COUNT(gta.MedlemID) >= gt.MaxDeltagare
ORDER BY gt.Starttid;

-- Fråga 4: Hur många bokningar har varje bana haft den senaste månaden?
SELECT
    ba.BanaID,
    ba.Bannummer,
    ba.Miljo,
    COUNT(b.BokningID) AS AntalBokningarSenasteManaden
FROM Bana AS ba
LEFT JOIN Bokning AS b
    ON ba.BanaID = b.BanaID
   AND b.Starttid >= DATEADD(MONTH, -1, GETDATE())
   AND b.AvbokadTidpunkt IS NULL
GROUP BY
    ba.BanaID,
    ba.Bannummer,
    ba.Miljo
ORDER BY ba.Bannummer;

-- Fråga 5: Vilka medlemmar har inte gjort någon bokning eller deltagit i någon träning?
SELECT
    m.MedlemID,
    m.Fornamn,
    m.Efternamn,
    m.Epost
FROM Medlem AS m
LEFT JOIN Bokning AS b
    ON m.MedlemID = b.BokadAvMedlemID
   AND b.AvbokadTidpunkt IS NULL
LEFT JOIN BokningMedspelare AS bm
    ON m.MedlemID = bm.MedlemID
LEFT JOIN GrupptraningAnmalan AS gta
    ON m.MedlemID = gta.MedlemID
WHERE b.BokningID IS NULL
  AND bm.BokningID IS NULL
  AND gta.GrupptraningID IS NULL
ORDER BY m.Efternamn, m.Fornamn;

-- Fråga 6: Vilka medlemmar på nivån Premium har spelat mest, räknat i antal bokningar?
SELECT
    m.MedlemID,
    m.Fornamn + ' ' + m.Efternamn AS Medlem,
    mn.Namn AS Medlemsniva,
    COUNT(DISTINCT spel.BokningID) AS AntalBokningar
FROM Medlem AS m
INNER JOIN Medlemsniva AS mn ON m.NivaID = mn.NivaID
LEFT JOIN (
    SELECT BokningID, BokadAvMedlemID AS MedlemID
    FROM Bokning
    WHERE AvbokadTidpunkt IS NULL
    UNION ALL
    SELECT bm.BokningID, bm.MedlemID
    FROM BokningMedspelare AS bm
    INNER JOIN Bokning AS b ON bm.BokningID = b.BokningID
    WHERE b.AvbokadTidpunkt IS NULL
) AS spel ON m.MedlemID = spel.MedlemID
WHERE mn.Namn = 'Premium'
GROUP BY
    m.MedlemID,
    m.Fornamn,
    m.Efternamn,
    mn.Namn
ORDER BY AntalBokningar DESC, Medlem;

-- Fråga 7: Hur stor är hallens månadsintäkt från medlemsavgifter per medlemsnivå?
SELECT
    mn.NivaID,
    mn.Namn AS Medlemsniva,
    mn.Manadsavgift,
    COUNT(m.MedlemID) AS AntalMedlemmar,
    COUNT(m.MedlemID) * mn.Manadsavgift AS TotalManadsintakt
FROM Medlemsniva AS mn
LEFT JOIN Medlem AS m ON mn.NivaID = m.NivaID
GROUP BY
    mn.NivaID,
    mn.Namn,
    mn.Manadsavgift
ORDER BY TotalManadsintakt DESC;

-- Fråga 8: Vilken tränare har flest anmälda deltagare totalt?
SELECT TOP 1 WITH TIES
    t.TranareID,
    t.Fornamn + ' ' + t.Efternamn AS Tranare,
    t.Licensniva,
    COUNT(gta.MedlemID) AS TotaltAnmaldaDeltagare
FROM Tranare AS t
LEFT JOIN Grupptraning AS gt ON t.TranareID = gt.TranareID
LEFT JOIN GrupptraningAnmalan AS gta ON gt.GrupptraningID = gta.GrupptraningID
GROUP BY
    t.TranareID,
    t.Fornamn,
    t.Efternamn,
    t.Licensniva
ORDER BY TotaltAnmaldaDeltagare DESC;

-- CRUD: INSERT – Ny medlem anmäler sig till en gruppträning
INSERT INTO GrupptraningAnmalan (GrupptraningID, MedlemID)
VALUES (2, 5);

-- CRUD: UPDATE – Avboka en aktiv bokning (sparas med AvbokadTidpunkt, tas inte bort)
UPDATE Bokning
SET AvbokadTidpunkt = SYSDATETIME()
WHERE BokningID = 5
  AND AvbokadTidpunkt IS NULL;

-- CRUD: DELETE – Ta bort en anmälan från en gruppträning
DELETE FROM GrupptraningAnmalan
WHERE GrupptraningID = 2
  AND MedlemID = 5;
GO