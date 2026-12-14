-- Del A
-- 1.
-- Ägarinformationen upprepas flera gånger i tabellen,
-- Anna Berg förekommer exempelvis på tre rader.
-- Detta ger uppdateringsproblem eftersom telefonnumret måste
-- ändras på flera ställen om Anna byter nummer.
-- Om en rad missas får databasen inkonsistent information,
-- där samma person har olika telefonnummer, en så kallad "uppdateringsanomali".

-- 2.
DROP DATABASE IF EXISTS vetclinic;

CREATE DATABASE vetclinic;

USE vetclinic;

CREATE TABLE owner (
    owner_id int auto_increment primary key,
    name varchar(100),
    phone varchar(30)
);

CREATE TABLE pet (
    pet_id   int auto_increment primary key,
    owner_id int,
    name     varchar(100),
    species  varchar(50),

    foreign key (owner_id) references owner (owner_id)
);

CREATE TABLE visit (
    visit_id   int auto_increment primary key,
    pet_id     int,
    visit_date date,
    diagnosis  varchar(100),
    fee        decimal(10, 2),

    foreign key (pet_id) references pet (pet_id)
);

-- 3.
INSERT INTO owner(name, phone)
VALUES
    ('Anna Berg', '070-1111111'),
    ('Erik Holm', '070-2222222'),
    ('Sara Lind', '070-3333333'),
    ('Nanga Kam', '070-4444444'); -- Mig själv
select count(*) from owner;
select * from owner;

INSERT INTO pet(name, species, owner_id)
VALUES
    ('Rex', 'Hund', 1),
    ('Misse', 'Katt', 1),
    ('Bella', 'Hund', 2),
    ('Pelle', 'Kanin', 3),
    ('Solero', 'Katt', 4); -- Mitt djur
select count(*) from pet;
select * from pet;

INSERT INTO visit(pet_id, visit_date, diagnosis, fee)
VALUES
    (1,'2026-01-10','Vaccination',450),
    (1,'2026-03-02','Kloklippning',150),
    (2,'2026-02-14','Öroninflammation',600),
    (3,'2026-01-20','Hälta',800),
    (3,'2026-04-05','Kontroll',300),
    (4,'2026-02-28','Tandkontroll',350);
select count(*) from visit;
select * from visit;

-- Sammanställer select count(*) frågorna jag skrev under varje tabell.
select
    (select count(*) from owner) as antal_ägare,
    (select count(*) from pet) as antal_djur,
    (select count(*) from visit) as antal_besök;

-- ----- Del B ----------
-- 4. Använder ALTER för att lägga till regler och checks.
ALTER TABLE pet
    MODIFY name varchar(100) NOT NULL;

ALTER TABLE owner
    MODIFY phone varchar(30) UNIQUE ;

ALTER TABLE visit
    MODIFY fee decimal(10, 2) CHECK (fee >= 0);

-- 5. Försöker att bryta mot reglerna (och en check) jag precis lagt till.
-- 5a. (Unique)
INSERT INTO owner(name, phone)
    VALUES ('Test Person', '070-1111111');
-- Felmeddelande: [23000][1062] Duplicate entry '070-1111111' for key 'owner.phone'
-- Resultat: Som förväntat, regeln UNIQUE tillåter inte duplicate entry.

-- 5b. (Check)
INSERT INTO visit(pet_id, visit_date, diagnosis, fee)
    VALUES (1, '2026-05-01', 'Test', -100);
-- Felmeddelande: [HY000][3819] Check constraint 'visit_chk_1' is violated.
-- Resultat: Som förväntat, check (fee >= 0) tillåter inte negativ fee.

-- 5c. (Foreign key)
INSERT INTO pet(name, species, owner_id)
    VALUES ('Ghost', 'Hund', 999);
-- Felmeddelande: [23000][1452] Cannot add or update a child row:
-- a foreign key constraint fails (`vetclinic`.`pet`,
-- CONSTRAINT `pet_ibfk_1` FOREIGN KEY (`owner_id`) REFERENCES `owner` (`owner_id`))
-- Resultat: Som förväntat, den bryter mot foreign key relationen, mappad till owner_id.

-- 6.
START TRANSACTION;
INSERT INTO owner(name, phone)
    VALUES ('Henke Lars', '070-5555555');
select * from owner;
-- Henke Lars fick owner_id = 7. Jag gissar på att owner_id -> 5 & 6 hoppades över pågrund av
-- dem misslyckade inserten i 5a (unique regeln).
-- Så det verkar alltså som att auto_increment "triggas" ändå varje gång en insert körs.
select * from pet;
UPDATE pet
SET owner_id = LAST_INSERT_ID()
    WHERE pet_id = 1;
COMMIT;

-- Del C -> JdbcPets.java och JpaPets.java samt Pet.java

-- Del D --
-- 9.
CREATE TABLE species (
    species_id  INT AUTO_INCREMENT PRIMARY KEY,
    species_name VARCHAR(50) UNIQUE NOT NULL
);

INSERT INTO species (species_name)
SELECT DISTINCT species
FROM pet;

select * from species;

ALTER TABLE pet
    ADD COLUMN species_id INT;

UPDATE pet p
    JOIN species s
    ON p.species = s.species_name
SET p.species_id = s.species_id;

select * from pet;

ALTER TABLE pet
    ADD CONSTRAINT fk_pet_species
        FOREIGN KEY (species_id)
            REFERENCES species(species_id);

ALTER TABLE pet
    DROP COLUMN species;

select * from pet;

-- Genom att lagra djurarter i en separat tabell förhindras uppdaterings- och insättningsanomali.
-- Om species lagras som fri text kan samma djurart skrivas på olika sätt,
-- exempelvis "Hund", "hund" eller "Hunnd". Detta leder till inkonsekvent data.
-- Med en främmande nyckel kan endast giltiga värden från species-tabellen användas,
-- vilket säkerställer att samma djurart lagras på ett enhetligt sätt.

-- 10.
-- Man kan medvetet välja att inte normalisera en databas när prestanda är viktigare än att minimera duplicerad data.
-- Genom att lagra viss information på flera ställen kan man minska behovet av JOIN-operationer
-- och därmed göra läsningar snabbare. Ett exempel är ett datalager eller rapportsystem där stora mängder data analyseras.
-- Där kan man lagra kundnamn tillsammans med orderinformation trots att det innebär viss duplicering,
-- eftersom rapporter då kan genereras snabbare. Nackdelen är att databasen blir svårare att uppdatera konsekvent,
-- dessutom ökar risken för uppdateringsanomolier avsevärt jämfört med normalisering.
