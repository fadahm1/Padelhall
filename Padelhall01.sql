CREATE DATABASE Padelhall;
GO

USE Padelhall;
GO

-- 1. Tabeller utan främmande nycklar
CREATE TABLE Medlemsniva (
    NivaID INT IDENTITY(1,1) PRIMARY KEY,
    Namn VARCHAR(20) NOT NULL UNIQUE,
    Manadsavgift DECIMAL(10,2) NOT NULL CHECK (Manadsavgift >= 0),
    MaxBokningsdagarIForvag INT NOT NULL CHECK (MaxBokningsdagarIForvag >= 0)
);

CREATE TABLE Bana (
    BanaID INT IDENTITY(1,1) PRIMARY KEY,
    Bannummer INT NOT NULL UNIQUE CHECK (Bannummer > 0),
    Miljo VARCHAR(20) NOT NULL CHECK (Miljo IN ('Inomhus', 'Utomhus')),
    ArSingelbana BIT NOT NULL
);

CREATE TABLE Tranare (
    TranareID INT IDENTITY(1,1) PRIMARY KEY,
    Fornamn VARCHAR(50) NOT NULL,
    Efternamn VARCHAR(50) NOT NULL,
    Licensniva VARCHAR(50) NOT NULL
);

-- 2. Tabeller med främmande nycklar
CREATE TABLE Medlem (
    MedlemID INT IDENTITY(1,1) PRIMARY KEY,
    Fornamn VARCHAR(50) NOT NULL,
    Efternamn VARCHAR(50) NOT NULL,
    Epost VARCHAR(100) NOT NULL UNIQUE,
    Telefon VARCHAR(20) NOT NULL,
    Fodelsedatum DATE NOT NULL,
    NivaID INT NOT NULL,
    CONSTRAINT FK_Medlem_Medlemsniva FOREIGN KEY (NivaID)
        REFERENCES Medlemsniva(NivaID)
);

CREATE TABLE Bokning (
    BokningID INT IDENTITY(1,1) PRIMARY KEY,
    BanaID INT NOT NULL,
    BokadAvMedlemID INT NOT NULL,
    Starttid DATETIME2 NOT NULL,
    LangdMinuter INT NOT NULL CHECK (LangdMinuter IN (60, 90)),
    AvbokadTidpunkt DATETIME2 NULL,
    CONSTRAINT FK_Bokning_Bana FOREIGN KEY (BanaID)
        REFERENCES Bana(BanaID),
    CONSTRAINT FK_Bokning_Medlem FOREIGN KEY (BokadAvMedlemID)
        REFERENCES Medlem(MedlemID),
    CONSTRAINT CK_Bokning_AvbokningEfterStart CHECK (
        AvbokadTidpunkt IS NULL OR AvbokadTidpunkt >= Starttid
    )
);

-- Samma bana + starttid får bara finnas en gång bland aktiva bokningar
CREATE UNIQUE INDEX UQ_Bokning_AktivBanaStarttid
ON Bokning (BanaID, Starttid)
WHERE AvbokadTidpunkt IS NULL;

CREATE TABLE Grupptraning (
    GrupptraningID INT IDENTITY(1,1) PRIMARY KEY,
    TranareID INT NOT NULL,
    BanaID INT NOT NULL,
    Starttid DATETIME2 NOT NULL,
    LangdMinuter INT NOT NULL CHECK (LangdMinuter > 0),
    MaxDeltagare INT NOT NULL CHECK (MaxDeltagare > 0),
    CONSTRAINT FK_Grupptraning_Tranare FOREIGN KEY (TranareID)
        REFERENCES Tranare(TranareID),
    CONSTRAINT FK_Grupptraning_Bana FOREIGN KEY (BanaID)
        REFERENCES Bana(BanaID)
);

-- 3. Kopplingstabeller (många-till-många)
CREATE TABLE BokningMedspelare (
    BokningID INT NOT NULL,
    MedlemID INT NOT NULL,
    CONSTRAINT PK_BokningMedspelare PRIMARY KEY (BokningID, MedlemID),
    CONSTRAINT FK_BokningMedspelare_Bokning FOREIGN KEY (BokningID)
        REFERENCES Bokning(BokningID),
    CONSTRAINT FK_BokningMedspelare_Medlem FOREIGN KEY (MedlemID)
        REFERENCES Medlem(MedlemID)
);

CREATE TABLE GrupptraningAnmalan (
    GrupptraningID INT NOT NULL,
    MedlemID INT NOT NULL,
    Anmalningstidpunkt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_GrupptraningAnmalan PRIMARY KEY (GrupptraningID, MedlemID),
    CONSTRAINT FK_GrupptraningAnmalan_Grupptraning FOREIGN KEY (GrupptraningID)
        REFERENCES Grupptraning(GrupptraningID),
    CONSTRAINT FK_GrupptraningAnmalan_Medlem FOREIGN KEY (MedlemID)
        REFERENCES Medlem(MedlemID)
);
GO