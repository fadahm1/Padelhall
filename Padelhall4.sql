USE Padelhall;
GO

-- Ta bort befintlig användare om den redan finns i databasen
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'PadelAppUser')
    DROP USER PadelAppUser;
GO

USE master;
GO

-- Ta bort befintlig login om den redan finns på servernivå
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'PadelAppLogin')
    DROP LOGIN PadelAppLogin;
GO

-- Skapa login på servernivå för en tänkt bokningsapp
CREATE LOGIN PadelAppLogin
WITH PASSWORD = 'BytUtDettaLosenord123!';
GO

USE Padelhall;
GO

-- Skapa databasanvändare kopplad till login
CREATE USER PadelAppUser FOR LOGIN PadelAppLogin;
GO

-- Ge minsta behörighet som en bokningsapp behöver
GRANT SELECT ON Medlemsniva TO PadelAppUser;
GRANT SELECT ON Bana TO PadelAppUser;
GRANT SELECT ON Tranare TO PadelAppUser;
GRANT SELECT, INSERT, UPDATE ON Bokning TO PadelAppUser;
GRANT SELECT, INSERT, DELETE ON BokningMedspelare TO PadelAppUser;
GRANT SELECT, INSERT, DELETE ON Grupptraning TO PadelAppUser;
GRANT SELECT, INSERT, DELETE ON GrupptraningAnmalan TO PadelAppUser;
GRANT SELECT, INSERT, UPDATE ON Medlem TO PadelAppUser;
GO