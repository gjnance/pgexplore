-- Postgres Explorer Schema
-- Metadata tables in 'pgexplore' schema, sample data in 'sample_data' schema

-- Create schemas
CREATE SCHEMA IF NOT EXISTS pgexplore;
CREATE SCHEMA IF NOT EXISTS sample_data;

-- ============================================
-- METADATA TABLES (pgexplore schema)
-- ============================================

-- rules table - Relational display rules
CREATE TABLE IF NOT EXISTS pgexplore.rules (
    id SERIAL PRIMARY KEY,
    schema_name VARCHAR(128) NOT NULL,
    table_name VARCHAR(128) NOT NULL,
    column_name VARCHAR(128) NOT NULL,
    map_schema VARCHAR(128) NOT NULL,
    map_table VARCHAR(128) NOT NULL,
    map_column VARCHAR(128) NOT NULL,
    map_display VARCHAR(128) NOT NULL,
    UNIQUE (schema_name, table_name, column_name)
);

COMMENT ON TABLE pgexplore.rules IS 'Relational rules for display columns';
COMMENT ON COLUMN pgexplore.rules.schema_name IS 'Source schema';
COMMENT ON COLUMN pgexplore.rules.table_name IS 'Source table';
COMMENT ON COLUMN pgexplore.rules.column_name IS 'Source column with numeric ID';
COMMENT ON COLUMN pgexplore.rules.map_schema IS 'Target schema for lookup';
COMMENT ON COLUMN pgexplore.rules.map_table IS 'Target table for lookup';
COMMENT ON COLUMN pgexplore.rules.map_column IS 'Target column to match (usually id)';
COMMENT ON COLUMN pgexplore.rules.map_display IS 'Target column to display';

-- user_preferences table - User preferences per table
CREATE TABLE IF NOT EXISTS pgexplore.user_preferences (
    id SERIAL PRIMARY KEY,
    schema_name VARCHAR(128),
    table_name VARCHAR(128),
    var VARCHAR(64),
    value VARCHAR(64),
    username VARCHAR(64) DEFAULT ''
);

COMMENT ON TABLE pgexplore.user_preferences IS 'User preferences for settings per table';
CREATE INDEX IF NOT EXISTS idx_prefs_user_table ON pgexplore.user_preferences(schema_name, table_name, var, username);

-- user_roles table - RBAC role assignments
CREATE TABLE IF NOT EXISTS pgexplore.user_roles (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    role VARCHAR(32) NOT NULL DEFAULT 'viewer',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_role CHECK (role IN ('admin', 'editor', 'viewer'))
);

COMMENT ON TABLE pgexplore.user_roles IS 'Role-based access control assignments';
COMMENT ON COLUMN pgexplore.user_roles.email IS 'User email (from Azure AD)';
COMMENT ON COLUMN pgexplore.user_roles.role IS 'Role: admin (full access), user (read/write), viewer (read-only)';
CREATE INDEX IF NOT EXISTS idx_roles_email ON pgexplore.user_roles(email);

-- ============================================
-- SAMPLE DATA TABLES (sample_data schema)
-- ============================================

-- Countries table
CREATE TABLE IF NOT EXISTS sample_data.countries (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255),
    code VARCHAR(16)
);

-- 5 countries (ID 1 = United States, required by tests)
INSERT INTO sample_data.countries (id, name, code) VALUES
    (1, 'United States', 'US'),
    (2, 'United Kingdom', 'UK'),
    (3, 'Canada',         'CA'),
    (4, 'Australia',      'AU'),
    (5, 'Germany',        'DE')
ON CONFLICT (id) DO NOTHING;

SELECT setval('sample_data.countries_id_seq', (SELECT MAX(id) FROM sample_data.countries));

-- Regions table
CREATE TABLE IF NOT EXISTS sample_data.regions (
    id SERIAL PRIMARY KEY,
    region VARCHAR(255),
    country_id INTEGER
);

-- 15 regions (3 per country)
INSERT INTO sample_data.regions (id, region, country_id) VALUES
    -- United States
    (1,  'New England',       1),
    (2,  'Pacific Coast',     1),
    (3,  'Midwest',           1),
    -- United Kingdom
    (4,  'Southern England',  2),
    (5,  'Northern England',  2),
    (6,  'Scotland',          2),
    -- Canada
    (7,  'Ontario',           3),
    (8,  'Quebec',            3),
    (9,  'British Columbia',  3),
    -- Australia
    (10, 'New South Wales',   4),
    (11, 'Victoria',          4),
    (12, 'Queensland',        4),
    -- Germany
    (13, 'Bavaria',           5),
    (14, 'Saxony',            5),
    (15, 'Rhineland',         5)
ON CONFLICT (id) DO NOTHING;

SELECT setval('sample_data.regions_id_seq', (SELECT MAX(id) FROM sample_data.regions));

-- Localities table
CREATE TABLE IF NOT EXISTS sample_data.localities (
    id SERIAL PRIMARY KEY,
    locality VARCHAR(255),
    region_id INTEGER
);

-- 45 localities (3 per region)
INSERT INTO sample_data.localities (id, locality, region_id) VALUES
    -- New England (region 1)
    (1,  'Gotham City',    1),
    (2,  'Metropolis',     1),
    (3,  'Springfield',    1),
    -- Pacific Coast (region 2)
    (4,  'Star City',      2),
    (5,  'Central City',   2),
    (6,  'Coast City',     2),
    -- Midwest (region 3)
    (7,  'Smallville',     3),
    (8,  'Riverdale',      3),
    (9,  'Bedrock',        3),
    -- Southern England (region 4)
    (10, 'Sunnydale',      4),
    (11, 'Westville',      4),
    (12, 'Castleford',     4),
    -- Northern England (region 5)
    (13, 'Hogsmeade',      5),
    (14, 'Northshire',     5),
    (15, 'Hartfield',      5),
    -- Scotland (region 6)
    (16, 'Dunbridge',      6),
    (17, 'Highcliff',      6),
    (18, 'Lochmore',       6),
    -- Ontario (region 7)
    (19, 'Mapleford',      7),
    (20, 'Lakeside',       7),
    (21, 'Clearwater',     7),
    -- Quebec (region 8)
    (22, 'Bellevue',       8),
    (23, 'Riviere-Sud',    8),
    (24, 'Mont-Fleury',    8),
    -- British Columbia (region 9)
    (25, 'Evergreen',      9),
    (26, 'Pinecrest',      9),
    (27, 'Cedar Ridge',    9),
    -- New South Wales (region 10)
    (28, 'Harbourview',   10),
    (29, 'Sandstone Bay', 10),
    (30, 'Koalaburg',     10),
    -- Victoria (region 11)
    (31, 'Fernvale',      11),
    (32, 'Goldfields',    11),
    (33, 'Wattlebrook',   11),
    -- Queensland (region 12)
    (34, 'Suncoast',      12),
    (35, 'Tropicana',     12),
    (36, 'Reefside',      12),
    -- Bavaria (region 13)
    (37, 'Neuhaven',      13),
    (38, 'Bergdorf',      13),
    (39, 'Waldheim',      13),
    -- Saxony (region 14)
    (40, 'Steinburg',     14),
    (41, 'Fichtenbach',   14),
    (42, 'Heidedorf',     14),
    -- Rhineland (region 15)
    (43, 'Weinburg',      15),
    (44, 'Rheintal',      15),
    (45, 'Moselau',       15)
ON CONFLICT (id) DO NOTHING;

SELECT setval('sample_data.localities_id_seq', (SELECT MAX(id) FROM sample_data.localities));

-- Contacts table
CREATE TABLE IF NOT EXISTS sample_data.contacts (
    id SERIAL PRIMARY KEY,
    name_last VARCHAR(128) NOT NULL DEFAULT '',
    name_first VARCHAR(128) NOT NULL DEFAULT '',
    phone_mobile VARCHAR(32) DEFAULT '',
    phone_home VARCHAR(32) DEFAULT '',
    phone_work VARCHAR(32) DEFAULT '',
    phone_fax VARCHAR(32) DEFAULT NULL,
    street TEXT,
    locality_id INTEGER,
    region_id INTEGER,
    postcode VARCHAR(16) DEFAULT NULL,
    country_id INTEGER,
    email1 VARCHAR(128) DEFAULT '',
    email2 VARCHAR(128) DEFAULT '',
    birthdate DATE DEFAULT NULL,
    notes TEXT
);

-- ~207 fictional/comic characters spread across all 45 localities
INSERT INTO sample_data.contacts (id, name_last, name_first, phone_mobile, phone_home, phone_work, street, locality_id, region_id, postcode, country_id, email1, notes, birthdate) VALUES
    -- Gotham City (locality 1, New England, United States)
    (1, 'Wayne', 'Bruce', '555-0001', '555-1001', '555-2001', '1 Wayne Manor Drive', 1, 1, '10001', 1, 'bruce.wayne@example.com', 'Billionaire vigilante and protector of Gotham.', '1950-01-01'),
    (2, 'Grayson', 'Dick', '555-0002', '555-1002', '555-2002', '2 Haley Circus Lane', 1, 1, '10002', 1, 'dick.grayson@example.com', 'Former acrobat, first apprentice to the Bat.', '1950-02-01'),
    (3, 'Gordon', 'Barbara', '555-0003', '555-1003', '555-2003', '3 Oracle Tower', 1, 1, '10003', 1, 'barbara.gordon@example.com', 'Expert hacker and information broker.', '1950-03-01'),
    (4, 'Gordon', 'James', '555-0004', '555-1004', '555-2004', '4 GCPD Headquarters Ave', 1, 1, '10004', 1, 'james.gordon@example.com', 'Gotham City Police Commissioner.', '1950-04-01'),
    (5, 'Pennyworth', 'Alfred', '555-0005', '555-1005', '555-2005', '5 Wayne Estate Road', 1, 1, '10005', 1, 'alfred.pennyworth@example.com', 'Loyal butler and guardian of Wayne Manor.', '1950-05-01'),
    -- Metropolis (locality 2, New England, United States)
    (6, 'Kent', 'Clark', '555-0006', '555-1006', '555-2006', '344 Clinton Street', 2, 1, '10006', 1, 'clark.kent@example.com', 'Reporter at the Daily Planet and Man of Steel.', '1950-06-01'),
    (7, 'Lane', 'Lois', '555-0007', '555-1007', '555-2007', '1938 Sullivan Lane', 2, 1, '10007', 1, 'lois.lane@example.com', 'Pulitzer Prize-winning investigative reporter.', '1950-07-01'),
    (8, 'Olsen', 'Jimmy', '555-0008', '555-1008', '555-2008', '8 Camera Row', 2, 1, '10008', 1, 'jimmy.olsen@example.com', 'Photojournalist and Superman''s pal.', '1950-08-01'),
    (9, 'White', 'Perry', '555-0009', '555-1009', '555-2009', '9 Daily Planet Plaza', 2, 1, '10009', 1, 'perry.white@example.com', 'Editor-in-chief of the Daily Planet.', '1950-09-01'),
    (10, 'Luthor', 'Lex', '555-0010', '555-1010', '555-2010', '10 LexCorp Tower', 2, 1, '10010', 1, 'lex.luthor@example.com', 'Ruthless CEO and archenemy of Superman.', '1950-10-01'),
    -- Springfield (locality 3, New England, United States)
    (11, 'Simpson', 'Homer', '555-0011', '555-1011', '555-2011', '742 Evergreen Terrace', 3, 1, '10011', 1, 'homer.simpson@example.com', 'Safety inspector at the Springfield Nuclear Plant.', '1950-11-01'),
    (12, 'Simpson', 'Marge', '555-0012', '555-1012', '555-2012', '742 Evergreen Terrace', 3, 1, '10012', 1, 'marge.simpson@example.com', 'Devoted homemaker with a towering blue hairdo.', '1950-12-01'),
    (13, 'Simpson', 'Bart', '555-0013', '555-1013', '555-2013', '742 Evergreen Terrace', 3, 1, '10013', 1, 'bart.simpson@example.com', 'Underachiever and proud of it, man.', '1951-01-01'),
    (14, 'Flanders', 'Ned', '555-0014', '555-1014', '555-2014', '743 Evergreen Terrace', 3, 1, '10014', 1, 'ned.flanders@example.com', 'Neighborino and devout churchgoer.', '1951-02-01'),
    (15, 'Burns', 'Montgomery', '555-0015', '555-1015', '555-2015', '1 Burns Manor', 3, 1, '10015', 1, 'monty.burns@example.com', 'Ancient billionaire owner of the nuclear plant.', '1951-03-01'),
    -- Star City (locality 4, Pacific Coast, United States)
    (16, 'Queen', 'Oliver', '555-0016', '555-1016', '555-2016', '16 Arrow Cave Road', 4, 2, '10016', 1, 'oliver.queen@example.com', 'Billionaire archer and vigilante.', '1951-04-01'),
    (17, 'Lance', 'Dinah', '555-0017', '555-1017', '555-2017', '17 Canary Cry Court', 4, 2, '10017', 1, 'dinah.lance@example.com', 'Martial arts expert with a sonic scream.', '1951-05-01'),
    (18, 'Harper', 'Roy', '555-0018', '555-1018', '555-2018', '18 Arsenal Lane', 4, 2, '10018', 1, 'roy.harper@example.com', 'Former sidekick turned independent hero.', '1951-06-01'),
    (19, 'Smoak', 'Felicity', '555-0019', '555-1019', '555-2019', '19 Overwatch Way', 4, 2, '10019', 1, 'felicity.smoak@example.com', 'Tech genius and expert hacker.', '1951-07-01'),
    (20, 'Merlyn', 'Malcolm', '555-0020', '555-1020', '555-2020', '20 Dark Archer Drive', 4, 2, '10020', 1, 'malcolm.merlyn@example.com', 'Master archer and former Ra''s al Ghul.', '1951-08-01'),
    -- Central City (locality 5, Pacific Coast, United States)
    (21, 'Allen', 'Barry', '555-0021', '555-1021', '555-2021', '21 Flash Way', 5, 2, '10021', 1, 'barry.allen@example.com', 'Forensic scientist and fastest man alive.', '1951-09-01'),
    (22, 'West', 'Iris', '555-0022', '555-1022', '555-2022', '22 Keystone Drive', 5, 2, '10022', 1, 'iris.west@example.com', 'Journalist and love interest of the Flash.', '1951-10-01'),
    (23, 'West', 'Joe', '555-0023', '555-1023', '555-2023', '23 Central City PD Ave', 5, 2, '10023', 1, 'joe.west@example.com', 'Veteran detective of the Central City PD.', '1951-11-01'),
    (24, 'Ramon', 'Cisco', '555-0024', '555-1024', '555-2024', '24 S.T.A.R. Labs Blvd', 5, 2, '10024', 1, 'cisco.ramon@example.com', 'Engineer and meta-human with vibration powers.', '1951-12-01'),
    (25, 'Snow', 'Caitlin', '555-0025', '555-1025', '555-2025', '25 Cryogenic Court', 5, 2, '10025', 1, 'caitlin.snow@example.com', 'Bioengineering specialist at S.T.A.R. Labs.', '1952-01-01'),
    -- Coast City (locality 6, Pacific Coast, United States)
    (26, 'Jordan', 'Hal', '555-0026', '555-1026', '555-2026', '26 Ferris Aircraft Road', 6, 2, '10026', 1, 'hal.jordan@example.com', 'Test pilot and Green Lantern of Sector 2814.', '1952-02-01'),
    (27, 'Ferris', 'Carol', '555-0027', '555-1027', '555-2027', '27 Ferris Air Plaza', 6, 2, '10027', 1, 'carol.ferris@example.com', 'CEO of Ferris Aircraft and Star Sapphire.', '1952-03-01'),
    (28, 'Kalmaku', 'Tom', '555-0028', '555-1028', '555-2028', '28 Pie Face Place', 6, 2, '10028', 1, 'tom.kalmaku@example.com', 'Inuit aircraft mechanic and Hal Jordan''s best friend.', '1952-04-01'),
    (29, 'Gardner', 'Guy', '555-0029', '555-1029', '555-2029', '29 Guy''s Bar Road', 6, 2, '10029', 1, 'guy.gardner@example.com', 'Brash Green Lantern from Baltimore.', '1952-05-01'),
    (30, 'Stewart', 'John', '555-0030', '555-1030', '555-2030', '30 Mosaic City Drive', 6, 2, '10030', 1, 'john.stewart@example.com', 'Architect and veteran Green Lantern.', '1952-06-01'),
    -- Smallville (locality 7, Midwest, United States)
    (31, 'Kent', 'Jonathan', '555-0031', '555-1031', '555-2031', '31 Kent Farm Lane', 7, 3, '10031', 1, 'jonathan.kent@example.com', 'Honest Kansas farmer who raised the Man of Steel.', '1952-07-01'),
    (32, 'Kent', 'Martha', '555-0032', '555-1032', '555-2032', '32 Sunflower Circle', 7, 3, '10032', 1, 'martha.kent@example.com', 'Warm-hearted foster mother of Clark Kent.', '1952-08-01'),
    (33, 'Lang', 'Lana', '555-0033', '555-1033', '555-2033', '33 Corn Row', 7, 3, '10033', 1, 'lana.lang@example.com', 'Clark Kent''s childhood sweetheart.', '1952-09-01'),
    (34, 'Ross', 'Pete', '555-0034', '555-1034', '555-2034', '34 Smallville Main St', 7, 3, '10034', 1, 'pete.ross@example.com', 'Clark Kent''s best friend and later Senator.', '1952-10-01'),
    (35, 'Sullivan', 'Chloe', '555-0035', '555-1035', '555-2035', '35 Torch Tower', 7, 3, '10035', 1, 'chloe.sullivan@example.com', 'Editor of the Smallville Torch newspaper.', '1952-11-01'),
    -- Riverdale (locality 8, Midwest, United States)
    (36, 'Andrews', 'Archie', '555-0036', '555-1036', '555-2036', '36 Maple Drive', 8, 3, '10036', 1, 'archie.andrews@example.com', 'All-American teen with a love of music.', '1952-12-01'),
    (37, 'Cooper', 'Betty', '555-0037', '555-1037', '555-2037', '37 Elm Street', 8, 3, '10037', 1, 'betty.cooper@example.com', 'Girl next door with a mysterious dark side.', '1953-01-01'),
    (38, 'Lodge', 'Veronica', '555-0038', '555-1038', '555-2038', '38 Pembroke Drive', 8, 3, '10038', 1, 'veronica.lodge@example.com', 'Wealthy socialite with a kind heart.', '1953-02-01'),
    (39, 'Jones', 'Jughead', '555-0039', '555-1039', '555-2039', '39 Beanie Boulevard', 8, 3, '10039', 1, 'jughead.jones@example.com', 'Burger-loving best friend of Archie.', '1953-03-01'),
    (40, 'Blossom', 'Cheryl', '555-0040', '555-1040', '555-2040', '40 Thornhill Estate', 8, 3, '10040', 1, 'cheryl.blossom@example.com', 'Riverdale''s most glamorous mean girl.', '1953-04-01'),
    -- Bedrock (locality 9, Midwest, United States)
    (41, 'Flintstone', 'Fred', '555-0041', '555-1041', '555-2041', '301 Cobblestone Way', 9, 3, '10041', 1, 'fred.flintstone@example.com', 'Quarry worker and founder of the Water Buffalo Lodge.', '1953-05-01'),
    (42, 'Flintstone', 'Wilma', '555-0042', '555-1042', '555-2042', '301 Cobblestone Way', 9, 3, '10042', 1, 'wilma.flintstone@example.com', 'Resourceful homemaker married to Fred.', '1953-06-01'),
    (43, 'Rubble', 'Barney', '555-0043', '555-1043', '555-2043', '302 Cobblestone Way', 9, 3, '10043', 1, 'barney.rubble@example.com', 'Good-natured neighbor and best friend of Fred.', '1953-07-01'),
    (44, 'Rubble', 'Betty', '555-0044', '555-1044', '555-2044', '302 Cobblestone Way', 9, 3, '10044', 1, 'betty.rubble@example.com', 'Cheerful homemaker and Wilma''s best friend.', '1953-08-01'),
    (45, 'Slate', 'George', '555-0045', '555-1045', '555-2045', '45 Rockhead Quarry Road', 9, 3, '10045', 1, 'george.slate@example.com', 'Fred Flintstone''s long-suffering boss.', '1953-09-01'),
    -- Sunnydale (locality 10, Southern England, United Kingdom)
    (46, 'Summers', 'Buffy', '555-0046', '555-1046', '555-2046', '1630 Revello Drive', 10, 4, '10046', 2, 'buffy.summers@example.com', 'Chosen one, the Vampire Slayer.', '1953-10-01'),
    (47, 'Giles', 'Rupert', '555-0047', '555-1047', '555-2047', '47 Watcher''s Walk', 10, 4, '10047', 2, 'rupert.giles@example.com', 'Librarian and Watcher to the Slayer.', '1953-11-01'),
    (48, 'Rosenberg', 'Willow', '555-0048', '555-1048', '555-2048', '48 Sycamore Street', 10, 4, '10048', 2, 'willow.rosenberg@example.com', 'Shy bookworm turned powerful witch.', '1953-12-01'),
    (49, 'Harris', 'Xander', '555-0049', '555-1049', '555-2049', '49 Harris Lane', 10, 4, '10049', 2, 'xander.harris@example.com', 'Everyman hero of the Scooby Gang.', '1954-01-01'),
    (50, 'Chase', 'Cordelia', '555-0050', '555-1050', '555-2050', '50 Chase Estate', 10, 4, '10050', 2, 'cordelia.chase@example.com', 'Sunnydale''s queen bee turned higher power.', '1954-02-01'),
    -- Westville (locality 11, Southern England, United Kingdom)
    (51, 'Holmes', 'Sherlock', '555-0051', '555-1051', '555-2051', '221B Baker Street', 11, 4, '10051', 2, 'sherlock.holmes@example.com', 'Consulting detective with extraordinary powers of deduction.', '1954-03-01'),
    (52, 'Watson', 'John', '555-0052', '555-1052', '555-2052', '221B Baker Street', 11, 4, '10052', 2, 'john.watson@example.com', 'Army doctor and loyal biographer of Sherlock Holmes.', '1954-04-01'),
    (53, 'Moriarty', 'James', '555-0053', '555-1053', '555-2053', '53 Moriarty Mansion', 11, 4, '10053', 2, 'james.moriarty@example.com', 'The Napoleon of Crime and Holmes''s nemesis.', '1954-05-01'),
    (54, 'Adler', 'Irene', '555-0054', '555-1054', '555-2054', '54 Adler Avenue', 11, 4, '10054', 2, 'irene.adler@example.com', 'Opera singer and the woman who outsmarted Holmes.', '1954-06-01'),
    (55, 'Lestrade', 'Gregory', '555-0055', '555-1055', '555-2055', '55 Scotland Yard Road', 11, 4, '10055', 2, 'gregory.lestrade@example.com', 'Scotland Yard detective inspector.', '1954-07-01'),
    -- Castleford (locality 12, Southern England, United Kingdom)
    (56, 'Marple', 'Jane', '555-0056', '555-1056', '555-2056', '56 St. Mary Mead Lane', 12, 4, '10056', 2, 'jane.marple@example.com', 'Sharp-eyed amateur sleuth from St. Mary Mead.', '1954-08-01'),
    (57, 'Poirot', 'Hercule', '555-0057', '555-1057', '555-2057', '57 Whitehaven Mansions', 12, 4, '10057', 2, 'hercule.poirot@example.com', 'Fastidious Belgian detective with little grey cells.', '1954-09-01'),
    (58, 'Hastings', 'Arthur', '555-0058', '555-1058', '555-2058', '58 Styles Court Road', 12, 4, '10058', 2, 'arthur.hastings@example.com', 'Poirot''s faithful companion and narrator.', '1954-10-01'),
    (59, 'Wimsey', 'Peter', '555-0059', '555-1059', '555-2059', '110A Piccadilly', 12, 4, '10059', 2, 'peter.wimsey@example.com', 'Aristocratic amateur detective and bibliophile.', '1954-11-01'),
    (60, 'Vane', 'Harriet', '555-0060', '555-1060', '555-2060', '60 Shrewsbury College Way', 12, 4, '10060', 2, 'harriet.vane@example.com', 'Crime novelist and Lord Peter''s partner.', '1954-12-01'),
    -- Hogsmeade (locality 13, Northern England, United Kingdom)
    (61, 'Potter', 'Harry', '555-0061', '555-1061', '555-2061', '4 Privet Drive', 13, 5, '10061', 2, 'harry.potter@example.com', 'The Boy Who Lived and Chosen One of the wizarding world.', '1955-01-01'),
    (62, 'Granger', 'Hermione', '555-0062', '555-1062', '555-2062', '62 Grimmauld Crescent', 13, 5, '10062', 2, 'hermione.granger@example.com', 'Brightest witch of her age and tireless advocate.', '1955-02-01'),
    (63, 'Weasley', 'Ron', '555-0063', '555-1063', '555-2063', '63 The Burrow Road', 13, 5, '10063', 2, 'ron.weasley@example.com', 'Loyal best friend and chess champion.', '1955-03-01'),
    (64, 'Weasley', 'Ginny', '555-0064', '555-1064', '555-2064', '64 The Burrow Road', 13, 5, '10064', 2, 'ginny.weasley@example.com', 'Talented Quidditch player and fierce duelist.', '1955-04-01'),
    (65, 'Longbottom', 'Neville', '555-0065', '555-1065', '555-2065', '65 Longbottom Lane', 13, 5, '10065', 2, 'neville.longbottom@example.com', 'Brave Gryffindor who destroyed the final Horcrux.', '1955-05-01'),
    -- Northshire (locality 14, Northern England, United Kingdom)
    (66, 'Stark', 'Tony', '555-0066', '555-1066', '555-2066', '66 Stark Tower Ave', 14, 5, '10066', 2, 'tony.stark@example.com', 'Genius billionaire in a suit of iron.', '1955-06-01'),
    (67, 'Potts', 'Pepper', '555-0067', '555-1067', '555-2067', '67 Potts Place', 14, 5, '10067', 2, 'pepper.potts@example.com', 'CEO of Stark Industries and Rescue.', '1955-07-01'),
    (68, 'Rhodes', 'James', '555-0068', '555-1068', '555-2068', '68 War Machine Way', 14, 5, '10068', 2, 'james.rhodes@example.com', 'Air Force colonel and War Machine.', '1955-08-01'),
    (69, 'Hogan', 'Happy', '555-0069', '555-1069', '555-2069', '69 Happy Lane', 14, 5, '10069', 2, 'happy.hogan@example.com', 'Head of security for Stark Industries.', '1955-09-01'),
    (70, 'Parker', 'Peter', '555-0070', '555-1070', '555-2070', '20 Ingram Street', 14, 5, '10070', 2, 'peter.parker@example.com', 'Friendly neighborhood Spider-Man.', '1955-10-01'),
    -- Hartfield (locality 15, Northern England, United Kingdom)
    (71, 'Rogers', 'Steve', '555-0071', '555-1071', '555-2071', '71 Star-Spangled Lane', 15, 5, '10071', 2, 'steve.rogers@example.com', 'Super-soldier and living legend.', '1955-11-01'),
    (72, 'Barnes', 'Bucky', '555-0072', '555-1072', '555-2072', '72 Winter Soldier Road', 15, 5, '10072', 2, 'bucky.barnes@example.com', 'Wartime sidekick turned Winter Soldier.', '1955-12-01'),
    (73, 'Carter', 'Peggy', '555-0073', '555-1073', '555-2073', '73 S.H.I.E.L.D. Street', 15, 5, '10073', 2, 'peggy.carter@example.com', 'Founder of S.H.I.E.L.D. and wartime hero.', '1956-01-01'),
    (74, 'Fury', 'Nick', '555-0074', '555-1074', '555-2074', '74 Helicarrier Boulevard', 15, 5, '10074', 2, 'nick.fury@example.com', 'Director of S.H.I.E.L.D. with an eye for talent.', '1956-02-01'),
    (75, 'Hill', 'Maria', '555-0075', '555-1075', '555-2075', '75 Triskelion Court', 15, 5, '10075', 2, 'maria.hill@example.com', 'Deputy Director of S.H.I.E.L.D.', '1956-03-01'),
    -- Dunbridge (locality 16, Scotland, United Kingdom)
    (76, 'Banner', 'Bruce', '555-0076', '555-1076', '555-2076', '76 Gamma Lab Road', 16, 6, '10076', 2, 'bruce.banner@example.com', 'Brilliant physicist who becomes the Hulk.', '1956-04-01'),
    (77, 'Romanoff', 'Natasha', '555-0077', '555-1077', '555-2077', '77 Black Widow Court', 16, 6, '10077', 2, 'natasha.romanoff@example.com', 'Former spy and master of disguise.', '1956-05-01'),
    (78, 'Barton', 'Clint', '555-0078', '555-1078', '555-2078', '78 Hawkeye Drive', 16, 6, '10078', 2, 'clint.barton@example.com', 'World''s greatest archer and family man.', '1956-06-01'),
    (79, 'Wilson', 'Sam', '555-0079', '555-1079', '555-2079', '79 Falcon Way', 16, 6, '10079', 2, 'sam.wilson@example.com', 'Veteran counselor and the new Captain America.', '1956-07-01'),
    (80, 'Lang', 'Scott', '555-0080', '555-1080', '555-2080', '80 Ant Farm Avenue', 16, 6, '10080', 2, 'scott.lang@example.com', 'Former thief turned size-changing hero.', '1956-08-01'),
    -- Highcliff (locality 17, Scotland, United Kingdom)
    (81, 'Maximoff', 'Wanda', '555-0081', '555-1081', '555-2081', '81 Scarlet Witch Lane', 17, 6, '10081', 2, 'wanda.maximoff@example.com', 'Chaos magic user and Scarlet Witch.', '1956-09-01'),
    (82, 'Maximoff', 'Pietro', '555-0082', '555-1082', '555-2082', '82 Quicksilver Road', 17, 6, '10082', 2, 'pietro.maximoff@example.com', 'Super-speedster twin of Wanda.', '1956-10-01'),
    (83, 'Pym', 'Hank', '555-0083', '555-1083', '555-2083', '83 Pym Technologies Drive', 17, 6, '10083', 2, 'hank.pym@example.com', 'Scientist who discovered Pym Particles.', '1956-11-01'),
    (84, 'Van Dyne', 'Janet', '555-0084', '555-1084', '555-2084', '84 Wasp Wing Way', 17, 6, '10084', 2, 'janet.vandyne@example.com', 'Fashion designer and founding Avenger.', '1956-12-01'),
    (85, 'Cage', 'Luke', '555-0085', '555-1085', '555-2085', '85 Harlem Diner Street', 17, 6, '10085', 2, 'luke.cage@example.com', 'Hero for hire with unbreakable skin.', '1957-01-01'),
    -- Lochmore (locality 18, Scotland, United Kingdom)
    (86, 'Storm', 'Johnny', '555-0086', '555-1086', '555-2086', '86 Baxter Building Blvd', 18, 6, '10086', 2, 'johnny.storm@example.com', 'Hot-headed youngest member of the Fantastic Four.', '1957-02-01'),
    (87, 'Storm', 'Susan', '555-0087', '555-1087', '555-2087', '87 Baxter Building Blvd', 18, 6, '10087', 2, 'susan.storm@example.com', 'Invisible Woman and heart of the Fantastic Four.', '1957-03-01'),
    (88, 'Richards', 'Reed', '555-0088', '555-1088', '555-2088', '88 Baxter Building Blvd', 18, 6, '10088', 2, 'reed.richards@example.com', 'Genius with a stretchy body and elastic mind.', '1957-04-01'),
    (89, 'Grimm', 'Ben', '555-0089', '555-1089', '555-2089', '89 Yancy Street', 18, 6, '10089', 2, 'ben.grimm@example.com', 'It''s clobberin'' time! The ever-lovin'' blue-eyed Thing.', '1957-05-01'),
    (90, 'Von Doom', 'Victor', '555-0090', '555-1090', '555-2090', '90 Castle Doom Road', 18, 6, '10090', 2, 'victor.vondoom@example.com', 'Monarch of Latveria and master of sorcery.', '1957-06-01'),
    -- Mapleford (locality 19, Ontario, Canada)
    (91, 'Logan', 'James', '555-0091', '555-1091', '555-2091', '91 Weapon X Road', 19, 7, '10091', 3, 'james.logan@example.com', 'Adamantium-clawed mutant with a healing factor.', '1957-07-01'),
    (92, 'Xavier', 'Charles', '555-0092', '555-1092', '555-2092', '1407 Graymalkin Lane', 19, 7, '10092', 3, 'charles.xavier@example.com', 'Telepath and founder of the Xavier School.', '1957-08-01'),
    (93, 'Grey', 'Jean', '555-0093', '555-1093', '555-2093', '93 Phoenix Fire Court', 19, 7, '10093', 3, 'jean.grey@example.com', 'Omega-level telepath and telekinetic.', '1957-09-01'),
    (94, 'Summers', 'Scott', '555-0094', '555-1094', '555-2094', '94 Cyclops Drive', 19, 7, '10094', 3, 'scott.summers@example.com', 'Field leader of the X-Men, shoots optic blasts.', '1957-10-01'),
    (95, 'McCoy', 'Hank', '555-0095', '555-1095', '555-2095', '95 Beast Lane', 19, 7, '10095', 3, 'hank.mccoy@example.com', 'Brilliant scientist and agile blue-furred mutant.', '1957-11-01'),
    -- Lakeside (locality 20, Ontario, Canada)
    (96, 'Munroe', 'Ororo', '555-0096', '555-1096', '555-2096', '96 Storm Front Street', 20, 7, '10096', 3, 'ororo.munroe@example.com', 'Weather-wielding mutant and queen of Wakanda.', '1957-12-01'),
    (97, 'Wagner', 'Kurt', '555-0097', '555-1097', '555-2097', '97 Nightcrawler Alley', 20, 7, '10097', 3, 'kurt.wagner@example.com', 'Acrobatic mutant with teleportation powers.', '1958-01-01'),
    (98, 'Drake', 'Bobby', '555-0098', '555-1098', '555-2098', '98 Iceman Drive', 20, 7, '10098', 3, 'bobby.drake@example.com', 'Omega-level mutant who controls ice.', '1958-02-01'),
    (99, 'Lee', 'Jubilation', '555-0099', '555-1099', '555-2099', '99 Jubilee Lane', 20, 7, '10099', 3, 'jubilation.lee@example.com', 'Energetic mutant who generates fireworks.', '1958-03-01'),
    (100, 'Braddock', 'Betsy', '555-0100', '555-1100', '555-2100', '100 Psylocke Place', 20, 7, '10100', 3, 'betsy.braddock@example.com', 'Telepathic ninja and Captain Britain.', '1958-04-01'),
    -- Clearwater (locality 21, Ontario, Canada)
    (101, 'LeBeau', 'Remy', '555-0101', '555-1101', '555-2101', '101 Gambit Gardens', 21, 7, '10101', 3, 'remy.lebeau@example.com', 'Cajun card-thrower with explosive charm.', '1958-05-01'),
    (102, 'Darkholme', 'Raven', '555-0102', '555-1102', '555-2102', '102 Mystique Manor', 21, 7, '10102', 3, 'raven.darkholme@example.com', 'Blue shape-shifting mutant spy.', '1958-06-01'),
    (103, 'Rasputin', 'Piotr', '555-0103', '555-1103', '555-2103', '103 Colossus Court', 21, 7, '10103', 3, 'piotr.rasputin@example.com', 'Gentle giant who transforms into organic steel.', '1958-07-01'),
    (104, 'Pryde', 'Kitty', '555-0104', '555-1104', '555-2104', '104 Shadowcat Alley', 21, 7, '10104', 3, 'kitty.pryde@example.com', 'Phase-shifting mutant and computer expert.', '1958-08-01'),
    (105, 'Cassidy', 'Sean', '555-0105', '555-1105', '555-2105', '105 Banshee Boulevard', 21, 7, '10105', 3, 'sean.cassidy@example.com', 'Irish mutant with a sonic scream.', '1958-09-01'),
    -- Bellevue (locality 22, Quebec, Canada)
    (106, 'Haddock', 'Archibald', '555-0106', '555-1106', '555-2106', '106 Marlinspike Hall', 22, 8, '10106', 3, 'archibald.haddock@example.com', 'Sea captain and loyal friend of Tintin.', '1958-10-01'),
    (107, 'Calculus', 'Cuthbert', '555-0107', '555-1107', '555-2107', '107 Cuthbert Court', 22, 8, '10107', 3, 'cuthbert.calculus@example.com', 'Absent-minded professor and inventor.', '1958-11-01'),
    (108, 'Castafiore', 'Bianca', '555-0108', '555-1108', '555-2108', '108 Diva Drive', 22, 8, '10108', 3, 'bianca.castafiore@example.com', 'Celebrated opera diva and friend of Tintin.', '1958-12-01'),
    (109, 'Dupond', 'Martin', '555-0109', '555-1109', '555-2109', '109 Detective Drive', 22, 8, '10109', 3, 'martin.dupond@example.com', 'Bumbling detective, often wrong but never in doubt.', '1959-01-01'),
    (110, 'Dupont', 'Pierre', '555-0110', '555-1110', '555-2110', '110 Detective Drive', 22, 8, '10110', 3, 'pierre.dupont@example.com', 'Bumbling detective, twin in confusion with Dupond.', '1959-02-01'),
    -- Riviere-Sud (locality 23, Quebec, Canada)
    (111, 'Brown', 'Charlie', '555-0111', '555-1111', '555-2111', '111 Birch Street', 23, 8, '10111', 3, 'charlie.brown@example.com', 'Good grief! Lovable blockhead of Peanuts fame.', '1959-03-01'),
    (112, 'Van Pelt', 'Lucy', '555-0112', '555-1112', '555-2112', '112 Psychiatric Booth Lane', 23, 8, '10112', 3, 'lucy.vanpelt@example.com', 'Crabby but well-meaning psychiatrist at 5 cents.', '1959-04-01'),
    (113, 'Van Pelt', 'Linus', '555-0113', '555-1113', '555-2113', '113 Security Blanket Way', 23, 8, '10113', 3, 'linus.vanpelt@example.com', 'Philosopher and believer in the Great Pumpkin.', '1959-05-01'),
    (114, 'Schroeder', 'Franz', '555-0114', '555-1114', '555-2114', '114 Piano Practice Road', 23, 8, '10114', 3, 'franz.schroeder@example.com', 'Beethoven devotee and toy piano prodigy.', '1959-06-01'),
    (115, 'Franklin', 'Evelyn', '555-0115', '555-1115', '555-2115', '115 Franklin Court', 23, 8, '10115', 3, 'evelyn.franklin@example.com', 'Thoughtful and level-headed member of the gang.', '1959-07-01'),
    -- Mont-Fleury (locality 24, Quebec, Canada)
    (116, 'Belacqua', 'Lyra', '555-0116', '555-1116', '555-2116', '116 Jordan College Lane', 24, 8, '10116', 3, 'lyra.belacqua@example.com', 'Wild child from Oxford with a truth-telling alethiometer.', '1959-08-01'),
    (117, 'Parry', 'Will', '555-0117', '555-1117', '555-2117', '117 Cittagazze Road', 24, 8, '10117', 3, 'will.parry@example.com', 'Bearer of the Subtle Knife.', '1959-09-01'),
    (118, 'Coulter', 'Marisa', '555-0118', '555-1118', '555-2118', '118 Golden Monkey Way', 24, 8, '10118', 3, 'marisa.coulter@example.com', 'Brilliant and ruthless agent of the Magisterium.', '1959-10-01'),
    (119, 'Asriel', 'Edward', '555-0119', '555-1119', '555-2119', '119 Svalbard Fortress Road', 24, 8, '10119', 3, 'edward.asriel@example.com', 'Explorer lord who bridges worlds.', '1959-11-01'),
    (120, 'Scoresby', 'Lee', '555-0120', '555-1120', '555-2120', '120 Aeronaut Avenue', 24, 8, '10120', 3, 'lee.scoresby@example.com', 'Texan aeronaut with an armoured polar bear ally.', '1959-12-01'),
    -- Evergreen (locality 25, British Columbia, Canada)
    (121, 'Strange', 'Stephen', '555-0121', '555-1121', '555-2121', '177A Bleecker Street', 25, 9, '10121', 3, 'stephen.strange@example.com', 'Sorcerer Supreme and master of the mystic arts.', '1960-01-01'),
    (122, 'Wong', 'Karsang', '555-0122', '555-1122', '555-2122', '122 Kamar-Taj Court', 25, 9, '10122', 3, 'karsang.wong@example.com', 'Master of the mystic arts and librarian.', '1960-02-01'),
    (123, 'Palmer', 'Christine', '555-0123', '555-1123', '555-2123', '123 Metro-General Way', 25, 9, '10123', 3, 'christine.palmer@example.com', 'Brilliant surgeon and Stephen Strange''s friend.', '1960-03-01'),
    (124, 'Mordo', 'Karl', '555-0124', '555-1124', '555-2124', '124 Ancient One Lane', 25, 9, '10124', 3, 'karl.mordo@example.com', 'Former ally of Strange turned zealous adversary.', '1960-04-01'),
    (125, 'Stanton', 'Zelma', '555-0125', '555-1125', '555-2125', '125 New York Sanctum Road', 25, 9, '10125', 3, 'zelma.stanton@example.com', 'Librarian of the Sanctum Sanctorum.', '1960-05-01'),
    -- Pinecrest (locality 26, British Columbia, Canada)
    (126, 'Danvers', 'Carol', '555-0126', '555-1126', '555-2126', '126 Binary Star Boulevard', 26, 9, '10126', 3, 'carol.danvers@example.com', 'Cosmic-powered hero and Earth''s mightiest Avenger.', '1960-06-01'),
    (127, 'Rambeau', 'Monica', '555-0127', '555-1127', '555-2127', '127 Spectrum Drive', 26, 9, '10127', 3, 'monica.rambeau@example.com', 'Energy-shifting hero who embodies the light.', '1960-07-01'),
    (128, 'Morse', 'Bobbi', '555-0128', '555-1128', '555-2128', '128 Mockingbird Lane', 26, 9, '10128', 3, 'bobbi.morse@example.com', 'Biologist and S.H.I.E.L.D. field agent.', '1960-08-01'),
    (129, 'Drew', 'Jessica', '555-0129', '555-1129', '555-2129', '129 Spider-Woman Web', 26, 9, '10129', 3, 'jessica.drew@example.com', 'Arachnid-powered spy and S.H.I.E.L.D. agent.', '1960-09-01'),
    (130, 'Jones', 'Jessica', '555-0130', '555-1130', '555-2130', '130 Alias Investigations', 26, 9, '10130', 3, 'jessica.jones@example.com', 'Hard-boiled private investigator with super strength.', '1960-10-01'),
    -- Cedar Ridge (locality 27, British Columbia, Canada)
    (131, 'Castle', 'Frank', '555-0131', '555-1131', '555-2131', '131 Central Park Way', 27, 9, '10131', 3, 'frank.castle@example.com', 'One-man war on crime. The Punisher.', '1960-11-01'),
    (132, 'Murdock', 'Matt', '555-0132', '555-1132', '555-2132', '132 Hell''s Kitchen Road', 27, 9, '10132', 3, 'matt.murdock@example.com', 'Blind lawyer who fights crime at night.', '1960-12-01'),
    (133, 'Nelson', 'Foggy', '555-0133', '555-1133', '555-2133', '133 Nelson & Murdock Ave', 27, 9, '10133', 3, 'foggy.nelson@example.com', 'Loyal attorney and Matt Murdock''s law partner.', '1961-01-01'),
    (134, 'Page', 'Karen', '555-0134', '555-1134', '555-2134', '134 New York Bulletin Way', 27, 9, '10134', 3, 'karen.page@example.com', 'Investigative journalist and friend to Daredevil.', '1961-02-01'),
    (135, 'Temple', 'Claire', '555-0135', '555-1135', '555-2135', '135 Metro-General Lane', 27, 9, '10135', 3, 'claire.temple@example.com', 'Night nurse who patches up street-level heroes.', '1961-03-01'),
    -- Harbourview (locality 28, New South Wales, Australia)
    (136, 'Bishop', 'Harold', '555-0136', '555-1136', '555-2136', '28 Ramsay Street', 28, 10, '10136', 4, 'harold.bishop@example.com', 'Pillar of the Erinsborough community.', '1961-04-01'),
    (137, 'Bishop', 'Madge', '555-0137', '555-1137', '555-2137', '28 Ramsay Street', 28, 10, '10137', 4, 'madge.bishop@example.com', 'Spirited matriarch of the Bishop household.', '1961-05-01'),
    (138, 'Ramsay', 'Scott', '555-0138', '555-1138', '555-2138', '26 Ramsay Street', 28, 10, '10138', 4, 'scott.ramsay@example.com', 'Journalist and neighbourhood romantic lead.', '1961-06-01'),
    (139, 'Kennedy', 'Karl', '555-0139', '555-1139', '555-2139', '28 Erinsborough Drive', 28, 10, '10139', 4, 'karl.kennedy@example.com', 'Local GP and aspiring rock musician.', '1961-07-01'),
    -- Sandstone Bay (locality 29, New South Wales, Australia)
    (140, 'Kennedy', 'Susan', '555-0140', '555-1140', '555-2140', '28 Erinsborough Drive', 29, 10, '10140', 4, 'susan.kennedy@example.com', 'School principal and moral compass of the street.', '1961-08-01'),
    (141, 'Rebecchi', 'Jarrod', '555-0141', '555-1141', '555-2141', '32 Ramsay Street', 29, 10, '10141', 4, 'jarrod.rebecchi@example.com', 'Solicitor known as Toadie to his friends.', '1961-09-01'),
    (142, 'Scully', 'Steph', '555-0142', '555-1142', '555-2142', '26 Erinsborough Close', 29, 10, '10142', 4, 'steph.scully@example.com', 'Motorcycle enthusiast and local hero.', '1961-10-01'),
    (143, 'Hoyland', 'Jack', '555-0143', '555-1143', '555-2143', '22 Ramsay Street', 29, 10, '10143', 4, 'jack.hoyland@example.com', 'Former football star turned man of faith.', '1961-11-01'),
    -- Koalaburg (locality 30, New South Wales, Australia)
    (144, 'Holt', 'Raymond', '555-0144', '555-1144', '555-2144', '99 Nine-Nine Precinct Ave', 30, 10, '10144', 4, 'raymond.holt@example.com', 'Dignified captain of the 99th precinct.', '1961-12-01'),
    (145, 'Peralta', 'Jake', '555-0145', '555-1145', '555-2145', '145 Pontiac Drive', 30, 10, '10145', 4, 'jake.peralta@example.com', 'Immature but brilliant detective.', '1962-01-01'),
    (146, 'Santiago', 'Amy', '555-0146', '555-1146', '555-2146', '146 Binder Boulevard', 30, 10, '10146', 4, 'amy.santiago@example.com', 'Rule-following detective and avid list-maker.', '1962-02-01'),
    (147, 'Diaz', 'Rosa', '555-0147', '555-1147', '555-2147', '147 Motorcycles Way', 30, 10, '10147', 4, 'rosa.diaz@example.com', 'Mysterious and terrifying detective.', '1962-03-01'),
    -- Fernvale (locality 31, Victoria, Australia)
    (148, 'Morales', 'Miles', '555-0148', '555-1148', '555-2148', '31 Brooklyn Bridge Road', 31, 11, '10148', 4, 'miles.morales@example.com', 'Spider-Man of Earth-1610, Afro-Latino hero.', '1962-04-01'),
    (149, 'Stacy', 'Gwen', '555-0149', '555-1149', '555-2149', '149 Spidergwen Way', 31, 11, '10149', 4, 'gwen.stacy@example.com', 'Ghost-Spider, police captain''s daughter.', '1962-05-01'),
    (150, 'Osborn', 'Harry', '555-0150', '555-1150', '555-2150', '150 Oscorp Tower Road', 31, 11, '10150', 4, 'harry.osborn@example.com', 'Peter Parker''s best friend and Oscorp heir.', '1962-06-01'),
    (151, 'Brant', 'Betty', '555-0151', '555-1151', '555-2151', '151 Daily Bugle Lane', 31, 11, '10151', 4, 'betty.brant@example.com', 'Journalist and Daily Bugle secretary.', '1962-07-01'),
    -- Goldfields (locality 32, Victoria, Australia)
    (152, 'Power', 'Alex', '555-0152', '555-1152', '555-2152', '152 Power Pack Place', 32, 11, '10152', 4, 'alex.power@example.com', 'Gravity-controlling eldest Power Pack sibling.', '1962-08-01'),
    (153, 'Power', 'Julie', '555-0153', '555-1153', '555-2153', '153 Lightspeed Lane', 32, 11, '10153', 4, 'julie.power@example.com', 'Lightspeed second sibling of Power Pack.', '1962-09-01'),
    (154, 'Power', 'Jack', '555-0154', '555-1154', '555-2154', '154 Mass Master Road', 32, 11, '10154', 4, 'jack.power@example.com', 'Mass-manipulating third sibling of Power Pack.', '1962-10-01'),
    (155, 'Richards', 'Franklin', '555-0155', '555-1155', '555-2155', '155 Baxter Building Blvd', 32, 11, '10155', 4, 'franklin.richards@example.com', 'Omega-level reality-warping son of Reed and Sue.', '1962-11-01'),
    -- Wattlebrook (locality 33, Victoria, Australia)
    (156, 'Roth', 'Rachel', '555-0156', '555-1156', '555-2156', '156 Titan Tower Rd', 33, 11, '10156', 4, 'rachel.roth@example.com', 'Empathic half-demon daughter of Trigon.', '1962-12-01'),
    (157, 'Anders', 'Koriand', '555-0157', '555-1157', '555-2157', '157 Starfire Blvd', 33, 11, '10157', 4, 'koriand.anders@example.com', 'Tamaranean princess who flies on starbolts.', '1963-01-01'),
    (158, 'Logan', 'Garfield', '555-0158', '555-1158', '555-2158', '158 Beast Boy Lane', 33, 11, '10158', 4, 'garfield.logan@example.com', 'Shape-shifting green-skinned Titan.', '1963-02-01'),
    (159, 'Stone', 'Victor', '555-0159', '555-1159', '555-2159', '159 Cyborg Court', 33, 11, '10159', 4, 'victor.stone@example.com', 'Half-man half-machine Titan, Booyah!', '1963-03-01'),
    -- Suncoast (locality 34, Queensland, Australia)
    (160, 'Jeffords', 'Terry', '555-0160', '555-1160', '555-2160', '160 Nine-Nine Gym Road', 34, 12, '10160', 4, 'terry.jeffords@example.com', 'Sergeant Terry Jeffords loves yoghurt and his daughters.', '1963-04-01'),
    (161, 'Boyle', 'Charles', '555-0161', '555-1161', '555-2161', '161 Foodie Lane', 34, 12, '10161', 4, 'charles.boyle@example.com', 'Sensitive detective and Jake''s devoted best friend.', '1963-05-01'),
    (162, 'Linetti', 'Gina', '555-0162', '555-1162', '555-2162', '162 Gina Lane', 34, 12, '10162', 4, 'gina.linetti@example.com', 'The human embodiment of unbothered.', '1963-06-01'),
    (163, 'Hitchcock', 'Don', '555-0163', '555-1163', '555-2163', '163 Hitchcock Road', 34, 12, '10163', 4, 'don.hitchcock@example.com', 'Veteran detective with a nose for snacks.', '1963-07-01'),
    -- Tropicana (locality 35, Queensland, Australia)
    (164, 'Uzumaki', 'Naruto', '555-0164', '555-1164', '555-2164', '164 Leaf Village Road', 35, 12, '10164', 4, 'naruto.uzumaki@example.com', 'Knucklehead ninja who never gives up his dream.', '1963-08-01'),
    (165, 'Uchiha', 'Sasuke', '555-0165', '555-1165', '555-2165', '165 Uchiha Clan Way', 35, 12, '10165', 4, 'sasuke.uchiha@example.com', 'Avenger of the Uchiha clan and Naruto''s rival.', '1963-09-01'),
    (166, 'Haruno', 'Sakura', '555-0166', '555-1166', '555-2166', '166 Medical Ninja Blvd', 35, 12, '10166', 4, 'sakura.haruno@example.com', 'Medic ninja with monstrous strength.', '1963-10-01'),
    (167, 'Hatake', 'Kakashi', '555-0167', '555-1167', '555-2167', '167 Copy Ninja Court', 35, 12, '10167', 4, 'kakashi.hatake@example.com', 'The Copy Ninja who reads Icha-Icha on patrol.', '1963-11-01'),
    -- Reefside (locality 36, Queensland, Australia)
    (168, 'Monkey', 'Luffy', '555-0168', '555-1168', '555-2168', '168 Straw Hat Cove', 36, 12, '10168', 4, 'luffy.monkey@example.com', 'Rubber-bodied pirate who will become King of the Pirates.', '1963-12-01'),
    (169, 'Roronoa', 'Zoro', '555-0169', '555-1169', '555-2169', '169 Three Sword Way', 36, 12, '10169', 4, 'zoro.roronoa@example.com', 'Three-sword style master aiming to be the world''s greatest.', '1964-01-01'),
    (170, 'Vinsmoke', 'Sanji', '555-0170', '555-1170', '555-2170', '170 Baratie Restaurant Rd', 36, 12, '10170', 4, 'sanji.vinsmoke@example.com', 'Chef and kick-fighting pirate with fiery legs.', '1964-02-01'),
    (171, 'Nico', 'Robin', '555-0171', '555-1171', '555-2171', '171 Poneglyph Path', 36, 12, '10171', 4, 'nico.robin@example.com', 'Archaeologist who can bloom limbs from any surface.', '1964-03-01'),
    -- Neuhaven (locality 37, Bavaria, Germany)
    (172, 'Braun', 'Heinrich', '555-0172', '555-1172', '555-2172', '172 Hauptstrasse', 37, 13, '10172', 5, 'heinrich.braun@example.com', 'Retired clockmaker with a gift for puzzles.', '1964-04-01'),
    (173, 'Hoffmann', 'Emma', '555-0173', '555-1173', '555-2173', '173 Blumenstrasse', 37, 13, '10173', 5, 'emma.hoffmann@example.com', 'Florist known for creative arrangements.', '1964-05-01'),
    (174, 'Fischer', 'Max', '555-0174', '555-1174', '555-2174', '174 Bachstrasse', 37, 13, '10174', 5, 'max.fischer@example.com', 'Local brewer and festival organiser.', '1964-06-01'),
    (175, 'Weber', 'Anna', '555-0175', '555-1175', '555-2175', '175 Kirchgasse', 37, 13, '10175', 5, 'anna.weber@example.com', 'Village schoolteacher and amateur botanist.', '1964-07-01'),
    -- Bergdorf (locality 38, Bavaria, Germany)
    (176, 'Mueller', 'Hans', '555-0176', '555-1176', '555-2176', '176 Dorfstrasse', 38, 13, '10176', 5, 'hans.mueller@example.com', 'Innkeeper of the Bergdorf Gasthaus.', '1964-08-01'),
    (177, 'Schmidt', 'Friedrich', '555-0177', '555-1177', '555-2177', '177 Bergweg', 38, 13, '10177', 5, 'friedrich.schmidt@example.com', 'Mountain guide and alpine rescue volunteer.', '1964-09-01'),
    (178, 'Meyer', 'Katharina', '555-0178', '555-1178', '555-2178', '178 Rosenweg', 38, 13, '10178', 5, 'katharina.meyer@example.com', 'Pastry chef famous for her Baumkuchen.', '1964-10-01'),
    (179, 'Becker', 'Werner', '555-0179', '555-1179', '555-2179', '179 Waldstrasse', 38, 13, '10179', 5, 'werner.becker@example.com', 'Forester and wildlife conservation officer.', '1964-11-01'),
    -- Waldheim (locality 39, Bavaria, Germany)
    (180, 'Schaefer', 'Thomas', '555-0180', '555-1180', '555-2180', '180 Forstweg', 39, 13, '10180', 5, 'thomas.schaefer@example.com', 'Lumberjack and woodcarving artisan.', '1964-12-01'),
    (181, 'Wolf', 'Elsa', '555-0181', '555-1181', '555-2181', '181 Waldpfad', 39, 13, '10181', 5, 'elsa.wolf@example.com', 'Wildlife photographer and nature guide.', '1965-01-01'),
    (182, 'Richter', 'Bruno', '555-0182', '555-1182', '555-2182', '182 Tannenstrasse', 39, 13, '10182', 5, 'bruno.richter@example.com', 'Retired professor of forest ecology.', '1965-02-01'),
    (183, 'Klein', 'Marie', '555-0183', '555-1183', '555-2183', '183 Heideweg', 39, 13, '10183', 5, 'marie.klein@example.com', 'Beekeeper and organic honey producer.', '1965-03-01'),
    -- Steinburg (locality 40, Saxony, Germany)
    (184, 'Stein', 'Johann', '555-0184', '555-1184', '555-2184', '184 Marktplatz', 40, 14, '10184', 5, 'johann.stein@example.com', 'Stonemason who restored the old town wall.', '1965-04-01'),
    (185, 'Ritter', 'Karl', '555-0185', '555-1185', '555-2185', '185 Ritterstrasse', 40, 14, '10185', 5, 'karl.ritter@example.com', 'Local historian and museum curator.', '1965-05-01'),
    (186, 'Keller', 'Sophie', '555-0186', '555-1186', '555-2186', '186 Kellerweg', 40, 14, '10186', 5, 'sophie.keller@example.com', 'Wine merchant and festival committee chair.', '1965-06-01'),
    (187, 'Lehmann', 'Franz', '555-0187', '555-1187', '555-2187', '187 Lehmannsgasse', 40, 14, '10187', 5, 'franz.lehmann@example.com', 'Clockmaker and watchmaker for three generations.', '1965-07-01'),
    -- Fichtenbach (locality 41, Saxony, Germany)
    (188, 'Herzog', 'Ernst', '555-0188', '555-1188', '555-2188', '188 Fichtenweg', 41, 14, '10188', 5, 'ernst.herzog@example.com', 'Retired engineer and model railway enthusiast.', '1965-08-01'),
    (189, 'Zimmermann', 'Nina', '555-0189', '555-1189', '555-2189', '189 Zimmermanngasse', 41, 14, '10189', 5, 'nina.zimmermann@example.com', 'Carpenter''s daughter turned architect.', '1965-09-01'),
    (190, 'Schuster', 'Petra', '555-0190', '555-1190', '555-2190', '190 Bachgasse', 41, 14, '10190', 5, 'petra.schuster@example.com', 'Cobbler and shoemaker in the traditional craft.', '1965-10-01'),
    (191, 'Lorenz', 'Hans', '555-0191', '555-1191', '555-2191', '191 Fichtenstrasse', 41, 14, '10191', 5, 'hans.lorenz@example.com', 'Postmaster and veteran stamp collector.', '1965-11-01'),
    -- Heidedorf (locality 42, Saxony, Germany)
    (192, 'Schwarz', 'Dieter', '555-0192', '555-1192', '555-2192', '192 Heidepfad', 42, 14, '10192', 5, 'dieter.schwarz@example.com', 'Sheep farmer on the Saxon heath.', '1965-12-01'),
    (193, 'Fuchs', 'Renate', '555-0193', '555-1193', '555-2193', '193 Fuchsgasse', 42, 14, '10193', 5, 'renate.fuchs@example.com', 'Herbalist and traditional remedy practitioner.', '1966-01-01'),
    (194, 'Berger', 'Guenter', '555-0194', '555-1194', '555-2194', '194 Bergpfad', 42, 14, '10194', 5, 'guenter.berger@example.com', 'Cheese maker and dairy farmer.', '1966-02-01'),
    (195, 'Krause', 'Monika', '555-0195', '555-1195', '555-2195', '195 Krausenstrasse', 42, 14, '10195', 5, 'monika.krause@example.com', 'Librarian and local genealogy researcher.', '1966-03-01'),
    -- Weinburg (locality 43, Rhineland, Germany)
    (196, 'Mosel', 'Karl', '555-0196', '555-1196', '555-2196', '196 Weinstrasse', 43, 15, '10196', 5, 'karl.mosel@example.com', 'Fifth-generation winemaker on the Mosel slopes.', '1966-04-01'),
    (197, 'Riesling', 'Helga', '555-0197', '555-1197', '555-2197', '197 Rieslingweg', 43, 15, '10197', 5, 'helga.riesling@example.com', 'Sommelier and wine educator.', '1966-05-01'),
    (198, 'Sauer', 'Brigitte', '555-0198', '555-1198', '555-2198', '198 Sauertal', 43, 15, '10198', 5, 'brigitte.sauer@example.com', 'Innkeeper and regional cuisine specialist.', '1966-06-01'),
    (199, 'Kraft', 'Werner', '555-0199', '555-1199', '555-2199', '199 Kraftstrasse', 43, 15, '10199', 5, 'werner.kraft@example.com', 'Cooper who makes barrels for the local wineries.', '1966-07-01'),
    -- Rheintal (locality 44, Rhineland, Germany)
    (200, 'Stein', 'Petra', '555-0200', '555-1200', '555-2200', '200 Rheinufer', 44, 15, '10200', 5, 'petra.stein@example.com', 'Rhine ferry captain for twenty years.', '1966-08-01'),
    (201, 'Fuchs', 'Wolfgang', '555-0201', '555-1201', '555-2201', '201 Rheingasse', 44, 15, '10201', 5, 'wolfgang.fuchs@example.com', 'Fisherman and river ecology advocate.', '1966-09-01'),
    (202, 'Bauer', 'Elfriede', '555-0202', '555-1202', '555-2202', '202 Winzerweg', 44, 15, '10202', 5, 'elfriede.bauer@example.com', 'Vineyard manager and award-winning wine judge.', '1966-10-01'),
    (203, 'Heinrich', 'Ursula', '555-0203', '555-1203', '555-2203', '203 Burgstrasse', 44, 15, '10203', 5, 'ursula.heinrich@example.com', 'Castle tour guide and medieval history expert.', '1966-11-01'),
    -- Moselau (locality 45, Rhineland, Germany)
    (204, 'Winzer', 'Georg', '555-0204', '555-1204', '555-2204', '204 Moselstrasse', 45, 15, '10204', 5, 'georg.winzer@example.com', 'Winemaker who pioneered organic viticulture locally.', '1966-12-01'),
    (205, 'Fluss', 'Christina', '555-0205', '555-1205', '555-2205', '205 Moselweg', 45, 15, '10205', 5, 'christina.fluss@example.com', 'River boat tour operator on the Moselle.', '1967-01-01'),
    (206, 'Berg', 'Friedrich', '555-0206', '555-1206', '555-2206', '206 Hangweg', 45, 15, '10206', 5, 'friedrich.berg@example.com', 'Vineyard owner on the steep Mosel slopes.', '1967-02-01'),
    (207, 'Tal', 'Anneliese', '555-0207', '555-1207', '555-2207', '207 Talstrasse', 45, 15, '10207', 5, 'anneliese.tal@example.com', 'Cheese and charcuterie shop owner in the valley.', '1967-03-01')
ON CONFLICT (id) DO NOTHING;

SELECT setval('sample_data.contacts_id_seq', (SELECT MAX(id) FROM sample_data.contacts));

-- ============================================
-- SAMPLE RELATION RULES
-- ============================================

INSERT INTO pgexplore.rules (schema_name, table_name, column_name, map_schema, map_table, map_column, map_display) VALUES
    ('sample_data', 'contacts', 'country_id', 'sample_data', 'countries', 'id', 'name'),
    ('sample_data', 'contacts', 'region_id', 'sample_data', 'regions', 'id', 'region'),
    ('sample_data', 'contacts', 'locality_id', 'sample_data', 'localities', 'id', 'locality'),
    ('sample_data', 'regions', 'country_id', 'sample_data', 'countries', 'id', 'name'),
    ('sample_data', 'localities', 'region_id', 'sample_data', 'regions', 'id', 'region')
ON CONFLICT (schema_name, table_name, column_name) DO NOTHING;
