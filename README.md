Examination – Databaser (BED26): Case C – Padelhallen Smashen

Det här projektet är en relationsdatabas i SQL Server för **Padelhallen Smashen i Partille**. Målet med databasen är att ersätta sms-bokningar och delade kalendrar med ett säkert system som stoppar dubbelbokningar och håller ordning på medlemmar, banor, bokningar och gruppträningar.

---

## 1. Hur man kör SQL-skripten


1. **`01_create.sql`** – Skapar databasen `Padelhall` och alla tabeller, nycklar och regler.
2. **`02_seed.sql`** – Lägger in testdata i alla tabeller (minst 5 rader i varje huvudtabell) samt specialfall som avbokade tider och en medlem utan bokningar.
3. **`03_queries.sql`** – Kör SQL-frågor som svarar på alla 8 frågor i uppgiften, samt visar `INSERT`, `UPDATE` och `DELETE`.
4. **`04_security.sql`** – Skapar ett inlogg (`PadelAppLogin`) och en databasanvändare (`PadelAppUser`) som bara får göra det bokningsappen behöver.

---

## 2. Slutligt ER-diagram

erDiagram
    Medlemsniva {
        INT NivaID PK "IDENTITY, NOT NULL"
        VARCHAR(20) Namn UK "NOT NULL"
        DECIMAL(10_2) Manadsavgift "NOT NULL"
        INT MaxBokningsdagarIForvag "NOT NULL"
    }
    Medlem {
        INT MedlemID PK "IDENTITY, NOT NULL"
        VARCHAR(50) Fornamn "NOT NULL"
        VARCHAR(50) Efternamn "NOT NULL"
        VARCHAR(100) Epost UK "NOT NULL"
        VARCHAR(20) Telefon "NOT NULL"
        DATE Fodelsedatum "NOT NULL"
        INT NivaID FK "NOT NULL"
    }
    Bana {
        INT BanaID PK "IDENTITY, NOT NULL"
        INT Bannummer UK "NOT NULL"
        VARCHAR(20) Miljo "NOT NULL"
        BIT ArSingelbana "NOT NULL"
    }
    Bokning {
        INT BokningID PK "IDENTITY, NOT NULL"
        INT BanaID FK "NOT NULL"
        INT BokadAvMedlemID FK "NOT NULL"
        DATETIME2 Starttid "NOT NULL"
        INT LangdMinuter "CHECK 60/90, NOT NULL"
        DATETIME2 AvbokadTidpunkt "NULL"
    }
    BokningMedspelare {
        INT BokningID PK,FK "NOT NULL"
        INT MedlemID PK,FK "NOT NULL"
    }
    Tranare {
        INT TranareID PK "IDENTITY, NOT NULL"
        VARCHAR(50) Fornamn "NOT NULL"
        VARCHAR(50) Efternamn "NOT NULL"
        VARCHAR(50) Licensniva "NOT NULL"
    }
    Grupptraning {
        INT GrupptraningID PK "IDENTITY, NOT NULL"
        INT TranareID FK "NOT NULL"
        INT BanaID FK "NOT NULL"
        DATETIME2 Starttid "NOT NULL"
        INT LangdMinuter "NOT NULL"
        INT MaxDeltagare "NOT NULL"
    }
    GrupptraningAnmalan {
        INT GrupptraningID PK,FK "NOT NULL"
        INT MedlemID PK,FK "NOT NULL"
        DATETIME2 Anmalningstidpunkt "NOT NULL"
    }
    Medlemsniva ||--o{ Medlem : "har"
    Medlem ||--o{ Bokning : "bokar"
    Bana ||--o{ Bokning : "bokas_for"
    Bokning ||--o{ BokningMedspelare : "har_medspelare"
    Medlem ||--o{ BokningMedspelare : "deltar_som_medspelare"
    Tranare ||--o{ Grupptraning : "leder"
    Bana ||--o{ Grupptraning : "anvands_vid"
    Grupptraning ||--o{ GrupptraningAnmalan : "har_anmalan"
    Medlem ||--o{ GrupptraningAnmalan : "anmaler_sig_till"

### Kort om tabellerna
* **`Medlemsniva`** – Sparar nivåerna (*Bas*, *Plus*, *Premium*), pris per månad och hur många dagar i förväg man får boka.
* **`Medlem`** – Sparar namn, kontaktuppgifter, födelsedatum och vilken medlemsnivå personen har.
* **`Bana`** – Hallens 6 banor, om de är inne eller ute och om det är singelbana.
* **`Bokning`** – Sparar vem som bokat vilken bana, starttid, längd (60 eller 90 min) och tidpunkt om passet avbokats.
* **`BokningMedspelare`** – Kopplingstabell mellan bokning och medlemmar som är med och spelar.
* **`Tranare`** – Sparar namn och licensnivå på hallens tränare.
* **`Grupptraning`** – Sparar träningspass, vilken tränare och bana som används, tid och max antal deltagare.
* **`GrupptraningAnmalan`** – Kopplingstabell som visar vilka medlemmar som är anmälda till vilken gruppträning.

---

## 3. Ändringar och antaganden efter muntlig redovisning

### Komplettering efter muntlig redovisning (Medspelare)
Under den muntliga redovisningen gick vi igenom regeln att **den som bokar kan lägga till upp till tre medspelare, som också måste vara medlemmar, och att en medlem kan vara medspelare i många bokningar**.
* **Så löste jag det:** Jag använder kopplingstabellen `BokningMedspelare` med en sammansatt primärnyckel `(BokningID, MedlemID)`. Det gör att en medlem kan vara med i många olika bokningar, men inte läggas till två gånger i samma bokning. Eftersom `MedlemID` är en främmande nyckel måste alla medspelare vara registrerade medlemmar.
* **Begränsning till max 3 medspelare:** En vanlig `CHECK`-regel i SQL kan inte räkna rader i en tabell. Därför styrs gränsen på max 3 medspelare per bokning i bokningsappen (eller med en trigger i databasen som stoppar insättning om det redan finns 3 medspelare på samma bokning).

### Övriga antaganden
* **Avbokningar:** Avbokade tider raderas inte. Istället fylls kolumnen `AvbokadTidpunkt` i. Ett unikt index (`UQ_Bokning_AktivBanaStarttid`) kontrollerar bara rader där `AvbokadTidpunkt IS NULL`, vilket gör att en avbokad bana direkt kan bokas igen av någon annan.
* **Singelbanor:** På singelbanor lägger bokaren bara till 1 medspelare, vilket fungerar bra med regeln om upp till tre medspelare.

---

## 4. Säkerhet och personuppgifter

### Känsliga uppgifter i databasen
Tabellen `Medlem` innehåller personuppgifter som **födelsedatum, e-post och telefonnummer**. Alla i verksamheten ska inte se allt:
* **Receptionen** behöver se alla uppgifter för att kunna hjälpa medlemmar.
* **Tränare** behöver bara se namnen på de som kommer på träningen, inte telefonnummer eller födelsedatum.
* **Bokningsappen (`PadelAppUser`)** har i `04_security.sql` bara fått rättigheter (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) på de tabeller den behöver använda, och får till exempel inte radera medlemmar eller ändra tabellerna.

### Skydda lösenord i applikationen
Man får **aldrig** skriva databasens lösenord direkt i programkoden eller ladda upp det till GitHub. Istället ska lösenordet ligga i en separat miljövariabel (*Environment Variable*) eller i en lokal `.env`-fil som inte laddas upp (läggs i `.gitignore`).

### Förhindra SQL-injektion
För att stoppa SQL-injektion ska applikationen alltid använda **parametriserade frågor** (*Prepared Statements*) när data skickas till databasen, istället för att klistra ihop textsträngar från användaren direkt i SQL-frågan.

---

## 5. Reflektion

### Ett designval med flera alternativ: Avbokningar
När jag designade tabellen `Bokning` funderade jag på två olika sätt att hantera avbokningar:
1. **Alternativ 1:** Ha två kolumner – en textkolumn `Status` ('Aktiv' / 'Avbokad') och en datumkolumn `AvbokadTidpunkt`.
2. **Alternativ 2 (Vald lösning):** Ha bara kolumnen `AvbokadTidpunkt`. Om den är `NULL` är bokningen aktiv, och om den har ett datum och klockslag är den avbokad.

Jag valde alternativ 2 eftersom det är enklare och minskar risken för fel (till exempel att `Status` råkar stå som 'Aktiv' fast det finns en avbokningstid).

### Risker med min lösning
* **Överlappande bokningstider:** Mitt unika index stoppar två bokningar på samma bana som börjar exakt samma klockslag. Men om någon bokar 90 minuter kl. 17:00 kan en annan person ändå boka kl. 18:00 på samma bana, vilket blir en krock.
* **Krock med gruppträning:** `Bokning` och `Grupptraning` ligger i två olika tabeller. Det finns därför en risk att en vanlig medlem bokar en bana samtidigt som en gruppträning ska vara på samma bana.

### Vad jag skulle göra annorlunda eller bygga vidare på
Om jag skulle bygga vidare på systemet i framtiden skulle jag:
* Skapa **triggers** i SQL Server som automatiskt stoppar bokningar som överlappar i tid, samt ser till att ingen kan lägga till fler än 3 medspelare eller boka tidigare än vad ens medlemsnivå tillåter.
* Skapa **vyer (`VIEW`)** för tränarna så att de bara ser förnamn och efternamn på deltagare och inte kommer åt känsliga personuppgifter.
* Koppla ihop bokningar och gruppträningar till en gemensam tidstabell så att en bana aldrig kan dubbelbokas mellan vanlig bokning och gruppträning.
