USE Padelhall;
GO

-- 1. Medlemsnivåer
INSERT INTO Medlemsniva (Namn, Manadsavgift, MaxBokningsdagarIForvag)
VALUES
    ('Bas', 199.00, 7),
    ('Plus', 399.00, 14),
    ('Premium', 699.00, 30);

-- 2. Banor
INSERT INTO Bana (Bannummer, Miljo, ArSingelbana)
VALUES
    (1, 'Inomhus', 0),
    (2, 'Inomhus', 0),
    (3, 'Inomhus', 1),
    (4, 'Inomhus', 1),
    (5, 'Utomhus', 0),
    (6, 'Utomhus', 0);

-- 3. Tränare
INSERT INTO Tranare (Fornamn, Efternamn, Licensniva)
VALUES
    ('Emma', 'Lindqvist', 'Steg 3'),
    ('Lucas', 'Bergstrom', 'Steg 2'),
    ('Sofia', 'Nystrom', 'Steg 3'),
    ('Oskar', 'Ek', 'Steg 1'),
    ('Hanna', 'Holmberg', 'Steg 2');

-- 4. Medlemmar (Astrid Holm har inga bokningar eller träningar som kantfall)
INSERT INTO Medlem (Fornamn, Efternamn, Epost, Telefon, Fodelsedatum, NivaID)
VALUES
    ('Maja', 'Svensson', 'maja.svensson@example.se', '070-111 22 33', '1995-04-12', 3),
    ('Liam', 'Karlsson', 'liam.karlsson@example.se', '070-222 33 44', '1992-08-21', 3),
    ('Nora', 'Nilsson', 'nora.nilsson@example.se', '070-333 44 55', '1998-01-15', 2),
    ('Hugo', 'Eriksson', 'hugo.eriksson@example.se', '070-444 55 66', '1989-11-03', 3),
    ('Ella', 'Gustafsson', 'ella.gustafsson@example.se', '070-555 66 77', '2001-06-30', 1),
    ('Astrid', 'Holm', 'astrid.holm@example.se', '070-666 77 88', '1996-09-19', 1);

-- 5. Bokningar (inklusive avbokad bokning som kantfall)
INSERT INTO Bokning (BanaID, BokadAvMedlemID, Starttid, LangdMinuter, AvbokadTidpunkt)
VALUES
    (1, 1, DATEADD(HOUR, 2, CAST(CAST(GETDATE() AS DATE) AS DATETIME2)), 60, NULL),
    (1, 2, DATEADD(HOUR, 4, CAST(CAST(GETDATE() AS DATE) AS DATETIME2)), 90, NULL),
    (2, 3, DATEADD(DAY, -3, GETDATE()), 60, NULL),
    (3, 1, DATEADD(DAY, -7, GETDATE()), 60, NULL),
    (4, 2, DATEADD(DAY, -10, GETDATE()), 90, NULL),
    (2, 4, DATEADD(DAY, -2, GETDATE()), 60, DATEADD(DAY, -2, DATEADD(HOUR, 1, GETDATE())));

-- 6. Medspelare i bokningar
INSERT INTO BokningMedspelare (BokningID, MedlemID)
VALUES
    (1, 2),
    (1, 3),
    (2, 1),
    (3, 4),
    (4, 2);

-- 7. Gruppträningar (pass 1 är fullbokat med max 2 deltagare)
INSERT INTO Grupptraning (TranareID, BanaID, Starttid, LangdMinuter, MaxDeltagare)
VALUES
    (1, 1, DATEADD(DAY, 2, GETDATE()), 60, 2),
    (1, 2, DATEADD(DAY, 4, GETDATE()), 90, 4),
    (2, 3, DATEADD(DAY, 5, GETDATE()), 60, 4),
    (3, 5, DATEADD(DAY, 6, GETDATE()), 60, 6),
    (4, 6, DATEADD(DAY, 7, GETDATE()), 90, 4);

-- 8. Anmälningar till gruppträningar
INSERT INTO GrupptraningAnmalan (GrupptraningID, MedlemID, Anmalningstidpunkt)
VALUES
    (1, 1, DATEADD(DAY, -3, GETDATE())),
    (1, 2, DATEADD(DAY, -2, GETDATE())),
    (2, 1, DATEADD(DAY, -2, GETDATE())),
    (2, 3, DATEADD(DAY, -1, GETDATE())),
    (3, 4, DATEADD(DAY, -1, GETDATE()));
GO