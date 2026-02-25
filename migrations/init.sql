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
INSERT INTO sample_data.contacts (id, name_last, name_first, street, locality_id, region_id, country_id, email1, notes) VALUES
    -- Gotham City (locality 1, New England, United States)
    (1,   'Wayne',       'Bruce',    '1 Wayne Manor Drive',        1, 1, 1, 'bruce.wayne@example.com',       'Billionaire vigilante and protector of Gotham.'),
    (2,   'Grayson',     'Dick',     '2 Haley Circus Lane',        1, 1, 1, 'dick.grayson@example.com',      'Former acrobat, first apprentice to the Bat.'),
    (3,   'Gordon',      'Barbara',  '3 Oracle Tower',             1, 1, 1, 'barbara.gordon@example.com',    'Expert hacker and information broker.'),
    (4,   'Gordon',      'James',    '4 GCPD Headquarters Ave',    1, 1, 1, 'james.gordon@example.com',      'Gotham City Police Commissioner.'),
    (5,   'Pennyworth',  'Alfred',   '5 Wayne Estate Road',        1, 1, 1, 'alfred.pennyworth@example.com', 'Loyal butler and guardian of Wayne Manor.'),
    -- Metropolis (locality 2, New England, United States)
    (6,   'Kent',        'Clark',    '344 Clinton Street',         2, 1, 1, 'clark.kent@example.com',        'Reporter at the Daily Planet and Man of Steel.'),
    (7,   'Lane',        'Lois',     '1938 Sullivan Lane',         2, 1, 1, 'lois.lane@example.com',         'Pulitzer Prize-winning investigative reporter.'),
    (8,   'Olsen',       'Jimmy',    '8 Camera Row',               2, 1, 1, 'jimmy.olsen@example.com',       'Photojournalist and Superman''s pal.'),
    (9,   'White',       'Perry',    '9 Daily Planet Plaza',       2, 1, 1, 'perry.white@example.com',       'Editor-in-chief of the Daily Planet.'),
    (10,  'Luthor',      'Lex',      '10 LexCorp Tower',           2, 1, 1, 'lex.luthor@example.com',        'Ruthless CEO and archenemy of Superman.'),
    -- Springfield (locality 3, New England, United States)
    (11,  'Simpson',     'Homer',    '742 Evergreen Terrace',      3, 1, 1, 'homer.simpson@example.com',     'Safety inspector at the Springfield Nuclear Plant.'),
    (12,  'Simpson',     'Marge',    '742 Evergreen Terrace',      3, 1, 1, 'marge.simpson@example.com',     'Devoted homemaker with a towering blue hairdo.'),
    (13,  'Simpson',     'Bart',     '742 Evergreen Terrace',      3, 1, 1, 'bart.simpson@example.com',      'Underachiever and proud of it, man.'),
    (14,  'Flanders',    'Ned',      '743 Evergreen Terrace',      3, 1, 1, 'ned.flanders@example.com',      'Neighborino and devout churchgoer.'),
    (15,  'Burns',       'Montgomery','1 Burns Manor',             3, 1, 1, 'monty.burns@example.com',       'Ancient billionaire owner of the nuclear plant.'),
    -- Star City (locality 4, Pacific Coast, United States)
    (16,  'Queen',       'Oliver',   '16 Arrow Cave Road',         4, 2, 1, 'oliver.queen@example.com',      'Billionaire archer and vigilante.'),
    (17,  'Lance',       'Dinah',    '17 Canary Cry Court',        4, 2, 1, 'dinah.lance@example.com',       'Martial arts expert with a sonic scream.'),
    (18,  'Harper',      'Roy',      '18 Arsenal Lane',            4, 2, 1, 'roy.harper@example.com',        'Former sidekick turned independent hero.'),
    (19,  'Smoak',       'Felicity', '19 Overwatch Way',           4, 2, 1, 'felicity.smoak@example.com',    'Tech genius and expert hacker.'),
    (20,  'Merlyn',      'Malcolm',  '20 Dark Archer Drive',       4, 2, 1, 'malcolm.merlyn@example.com',    'Master archer and former Ra''s al Ghul.'),
    -- Central City (locality 5, Pacific Coast, United States)
    (21,  'Allen',       'Barry',    '21 Flash Way',               5, 2, 1, 'barry.allen@example.com',       'Forensic scientist and fastest man alive.'),
    (22,  'West',        'Iris',     '22 Keystone Drive',          5, 2, 1, 'iris.west@example.com',         'Journalist and love interest of the Flash.'),
    (23,  'West',        'Joe',      '23 Central City PD Ave',     5, 2, 1, 'joe.west@example.com',          'Veteran detective of the Central City PD.'),
    (24,  'Ramon',       'Cisco',    '24 S.T.A.R. Labs Blvd',      5, 2, 1, 'cisco.ramon@example.com',       'Engineer and meta-human with vibration powers.'),
    (25,  'Snow',        'Caitlin',  '25 Cryogenic Court',         5, 2, 1, 'caitlin.snow@example.com',      'Bioengineering specialist at S.T.A.R. Labs.'),
    -- Coast City (locality 6, Pacific Coast, United States)
    (26,  'Jordan',      'Hal',      '26 Ferris Aircraft Road',    6, 2, 1, 'hal.jordan@example.com',        'Test pilot and Green Lantern of Sector 2814.'),
    (27,  'Ferris',      'Carol',    '27 Ferris Air Plaza',        6, 2, 1, 'carol.ferris@example.com',      'CEO of Ferris Aircraft and Star Sapphire.'),
    (28,  'Kalmaku',     'Tom',      '28 Pie Face Place',          6, 2, 1, 'tom.kalmaku@example.com',       'Inuit aircraft mechanic and Hal Jordan''s best friend.'),
    (29,  'Gardner',     'Guy',      '29 Guy''s Bar Road',         6, 2, 1, 'guy.gardner@example.com',       'Brash Green Lantern from Baltimore.'),
    (30,  'Stewart',     'John',     '30 Mosaic City Drive',       6, 2, 1, 'john.stewart@example.com',      'Architect and veteran Green Lantern.'),
    -- Smallville (locality 7, Midwest, United States)
    (31,  'Kent',        'Jonathan', '31 Kent Farm Lane',          7, 3, 1, 'jonathan.kent@example.com',     'Honest Kansas farmer who raised the Man of Steel.'),
    (32,  'Kent',        'Martha',   '32 Sunflower Circle',        7, 3, 1, 'martha.kent@example.com',       'Warm-hearted foster mother of Clark Kent.'),
    (33,  'Lang',        'Lana',     '33 Corn Row',                7, 3, 1, 'lana.lang@example.com',         'Clark Kent''s childhood sweetheart.'),
    (34,  'Ross',        'Pete',     '34 Smallville Main St',      7, 3, 1, 'pete.ross@example.com',         'Clark Kent''s best friend and later Senator.'),
    (35,  'Sullivan',    'Chloe',    '35 Torch Tower',             7, 3, 1, 'chloe.sullivan@example.com',    'Editor of the Smallville Torch newspaper.'),
    -- Riverdale (locality 8, Midwest, United States)
    (36,  'Andrews',     'Archie',   '36 Maple Drive',             8, 3, 1, 'archie.andrews@example.com',    'All-American teen with a love of music.'),
    (37,  'Cooper',      'Betty',    '37 Elm Street',              8, 3, 1, 'betty.cooper@example.com',      'Girl next door with a mysterious dark side.'),
    (38,  'Lodge',       'Veronica', '38 Pembroke Drive',          8, 3, 1, 'veronica.lodge@example.com',    'Wealthy socialite with a kind heart.'),
    (39,  'Jones',       'Jughead',  '39 Beanie Boulevard',        8, 3, 1, 'jughead.jones@example.com',     'Burger-loving best friend of Archie.'),
    (40,  'Blossom',     'Cheryl',   '40 Thornhill Estate',        8, 3, 1, 'cheryl.blossom@example.com',    'Riverdale''s most glamorous mean girl.'),
    -- Bedrock (locality 9, Midwest, United States)
    (41,  'Flintstone',  'Fred',     '301 Cobblestone Way',        9, 3, 1, 'fred.flintstone@example.com',   'Quarry worker and founder of the Water Buffalo Lodge.'),
    (42,  'Flintstone',  'Wilma',    '301 Cobblestone Way',        9, 3, 1, 'wilma.flintstone@example.com',  'Resourceful homemaker married to Fred.'),
    (43,  'Rubble',      'Barney',   '302 Cobblestone Way',        9, 3, 1, 'barney.rubble@example.com',     'Good-natured neighbor and best friend of Fred.'),
    (44,  'Rubble',      'Betty',    '302 Cobblestone Way',        9, 3, 1, 'betty.rubble@example.com',      'Cheerful homemaker and Wilma''s best friend.'),
    (45,  'Slate',       'George',   '45 Rockhead Quarry Road',    9, 3, 1, 'george.slate@example.com',      'Fred Flintstone''s long-suffering boss.'),
    -- Sunnydale (locality 10, Southern England, United Kingdom)
    (46,  'Summers',     'Buffy',    '1630 Revello Drive',         10, 4, 2, 'buffy.summers@example.com',     'Chosen one, the Vampire Slayer.'),
    (47,  'Giles',       'Rupert',   '47 Watcher''s Walk',         10, 4, 2, 'rupert.giles@example.com',      'Librarian and Watcher to the Slayer.'),
    (48,  'Rosenberg',   'Willow',   '48 Sycamore Street',         10, 4, 2, 'willow.rosenberg@example.com',  'Shy bookworm turned powerful witch.'),
    (49,  'Harris',      'Xander',   '49 Harris Lane',             10, 4, 2, 'xander.harris@example.com',     'Everyman hero of the Scooby Gang.'),
    (50,  'Chase',       'Cordelia', '50 Chase Estate',            10, 4, 2, 'cordelia.chase@example.com',    'Sunnydale''s queen bee turned higher power.'),
    -- Westville (locality 11, Southern England, United Kingdom)
    (51,  'Holmes',      'Sherlock', '221B Baker Street',          11, 4, 2, 'sherlock.holmes@example.com',   'Consulting detective with extraordinary powers of deduction.'),
    (52,  'Watson',      'John',     '221B Baker Street',          11, 4, 2, 'john.watson@example.com',       'Army doctor and loyal biographer of Sherlock Holmes.'),
    (53,  'Moriarty',    'James',    '53 Moriarty Mansion',        11, 4, 2, 'james.moriarty@example.com',    'The Napoleon of Crime and Holmes''s nemesis.'),
    (54,  'Adler',       'Irene',    '54 Adler Avenue',            11, 4, 2, 'irene.adler@example.com',       'Opera singer and the woman who outsmarted Holmes.'),
    (55,  'Lestrade',    'Gregory',  '55 Scotland Yard Road',      11, 4, 2, 'gregory.lestrade@example.com',  'Scotland Yard detective inspector.'),
    -- Castleford (locality 12, Southern England, United Kingdom)
    (56,  'Marple',      'Jane',     '56 St. Mary Mead Lane',      12, 4, 2, 'jane.marple@example.com',       'Sharp-eyed amateur sleuth from St. Mary Mead.'),
    (57,  'Poirot',      'Hercule',  '57 Whitehaven Mansions',     12, 4, 2, 'hercule.poirot@example.com',    'Fastidious Belgian detective with little grey cells.'),
    (58,  'Hastings',    'Arthur',   '58 Styles Court Road',       12, 4, 2, 'arthur.hastings@example.com',   'Poirot''s faithful companion and narrator.'),
    (59,  'Wimsey',      'Peter',    '110A Piccadilly',            12, 4, 2, 'peter.wimsey@example.com',      'Aristocratic amateur detective and bibliophile.'),
    (60,  'Vane',        'Harriet',  '60 Shrewsbury College Way',  12, 4, 2, 'harriet.vane@example.com',      'Crime novelist and Lord Peter''s partner.'),
    -- Hogsmeade (locality 13, Northern England, United Kingdom)
    (61,  'Potter',      'Harry',    '4 Privet Drive',             13, 5, 2, 'harry.potter@example.com',      'The Boy Who Lived and Chosen One of the wizarding world.'),
    (62,  'Granger',     'Hermione', '62 Grimmauld Crescent',      13, 5, 2, 'hermione.granger@example.com',  'Brightest witch of her age and tireless advocate.'),
    (63,  'Weasley',     'Ron',      '63 The Burrow Road',         13, 5, 2, 'ron.weasley@example.com',       'Loyal best friend and chess champion.'),
    (64,  'Weasley',     'Ginny',    '64 The Burrow Road',         13, 5, 2, 'ginny.weasley@example.com',     'Talented Quidditch player and fierce duelist.'),
    (65,  'Longbottom',  'Neville',  '65 Longbottom Lane',         13, 5, 2, 'neville.longbottom@example.com','Brave Gryffindor who destroyed the final Horcrux.'),
    -- Northshire (locality 14, Northern England, United Kingdom)
    (66,  'Stark',       'Tony',     '66 Stark Tower Ave',         14, 5, 2, 'tony.stark@example.com',        'Genius billionaire in a suit of iron.'),
    (67,  'Potts',       'Pepper',   '67 Potts Place',             14, 5, 2, 'pepper.potts@example.com',      'CEO of Stark Industries and Rescue.'),
    (68,  'Rhodes',      'James',    '68 War Machine Way',         14, 5, 2, 'james.rhodes@example.com',      'Air Force colonel and War Machine.'),
    (69,  'Hogan',       'Happy',    '69 Happy Lane',              14, 5, 2, 'happy.hogan@example.com',       'Head of security for Stark Industries.'),
    (70,  'Parker',      'Peter',    '20 Ingram Street',           14, 5, 2, 'peter.parker@example.com',      'Friendly neighborhood Spider-Man.'),
    -- Hartfield (locality 15, Northern England, United Kingdom)
    (71,  'Rogers',      'Steve',    '71 Star-Spangled Lane',      15, 5, 2, 'steve.rogers@example.com',      'Super-soldier and living legend.'),
    (72,  'Barnes',      'Bucky',    '72 Winter Soldier Road',     15, 5, 2, 'bucky.barnes@example.com',      'Wartime sidekick turned Winter Soldier.'),
    (73,  'Carter',      'Peggy',    '73 S.H.I.E.L.D. Street',     15, 5, 2, 'peggy.carter@example.com',      'Founder of S.H.I.E.L.D. and wartime hero.'),
    (74,  'Fury',        'Nick',     '74 Helicarrier Boulevard',   15, 5, 2, 'nick.fury@example.com',         'Director of S.H.I.E.L.D. with an eye for talent.'),
    (75,  'Hill',        'Maria',    '75 Triskelion Court',        15, 5, 2, 'maria.hill@example.com',        'Deputy Director of S.H.I.E.L.D.'),
    -- Dunbridge (locality 16, Scotland, United Kingdom)
    (76,  'Banner',      'Bruce',    '76 Gamma Lab Road',          16, 6, 2, 'bruce.banner@example.com',      'Brilliant physicist who becomes the Hulk.'),
    (77,  'Romanoff',    'Natasha',  '77 Black Widow Court',       16, 6, 2, 'natasha.romanoff@example.com',  'Former spy and master of disguise.'),
    (78,  'Barton',      'Clint',    '78 Hawkeye Drive',           16, 6, 2, 'clint.barton@example.com',      'World''s greatest archer and family man.'),
    (79,  'Wilson',      'Sam',      '79 Falcon Way',              16, 6, 2, 'sam.wilson@example.com',        'Veteran counselor and the new Captain America.'),
    (80,  'Lang',        'Scott',    '80 Ant Farm Avenue',         16, 6, 2, 'scott.lang@example.com',        'Former thief turned size-changing hero.'),
    -- Highcliff (locality 17, Scotland, United Kingdom)
    (81,  'Maximoff',    'Wanda',    '81 Scarlet Witch Lane',      17, 6, 2, 'wanda.maximoff@example.com',    'Chaos magic user and Scarlet Witch.'),
    (82,  'Maximoff',    'Pietro',   '82 Quicksilver Road',        17, 6, 2, 'pietro.maximoff@example.com',   'Super-speedster twin of Wanda.'),
    (83,  'Pym',         'Hank',     '83 Pym Technologies Drive',  17, 6, 2, 'hank.pym@example.com',          'Scientist who discovered Pym Particles.'),
    (84,  'Van Dyne',    'Janet',    '84 Wasp Wing Way',           17, 6, 2, 'janet.vandyne@example.com',     'Fashion designer and founding Avenger.'),
    (85,  'Cage',        'Luke',     '85 Harlem Diner Street',     17, 6, 2, 'luke.cage@example.com',         'Hero for hire with unbreakable skin.'),
    -- Lochmore (locality 18, Scotland, United Kingdom)
    (86,  'Storm',       'Johnny',   '86 Baxter Building Blvd',    18, 6, 2, 'johnny.storm@example.com',      'Hot-headed youngest member of the Fantastic Four.'),
    (87,  'Storm',       'Susan',    '87 Baxter Building Blvd',    18, 6, 2, 'susan.storm@example.com',       'Invisible Woman and heart of the Fantastic Four.'),
    (88,  'Richards',    'Reed',     '88 Baxter Building Blvd',    18, 6, 2, 'reed.richards@example.com',     'Genius with a stretchy body and elastic mind.'),
    (89,  'Grimm',       'Ben',      '89 Yancy Street',            18, 6, 2, 'ben.grimm@example.com',         'It''s clobberin'' time! The ever-lovin'' blue-eyed Thing.'),
    (90,  'Von Doom',    'Victor',   '90 Castle Doom Road',        18, 6, 2, 'victor.vondoom@example.com',    'Monarch of Latveria and master of sorcery.'),
    -- Mapleford (locality 19, Ontario, Canada)
    (91,  'Logan',       'James',    '91 Weapon X Road',           19, 7, 3, 'james.logan@example.com',       'Adamantium-clawed mutant with a healing factor.'),
    (92,  'Xavier',      'Charles',  '1407 Graymalkin Lane',       19, 7, 3, 'charles.xavier@example.com',    'Telepath and founder of the Xavier School.'),
    (93,  'Grey',        'Jean',     '93 Phoenix Fire Court',      19, 7, 3, 'jean.grey@example.com',         'Omega-level telepath and telekinetic.'),
    (94,  'Summers',     'Scott',    '94 Cyclops Drive',           19, 7, 3, 'scott.summers@example.com',     'Field leader of the X-Men, shoots optic blasts.'),
    (95,  'McCoy',       'Hank',     '95 Beast Lane',              19, 7, 3, 'hank.mccoy@example.com',        'Brilliant scientist and agile blue-furred mutant.'),
    -- Lakeside (locality 20, Ontario, Canada)
    (96,  'Munroe',      'Ororo',    '96 Storm Front Street',      20, 7, 3, 'ororo.munroe@example.com',      'Weather-wielding mutant and queen of Wakanda.'),
    (97,  'Wagner',      'Kurt',     '97 Nightcrawler Alley',      20, 7, 3, 'kurt.wagner@example.com',       'Acrobatic mutant with teleportation powers.'),
    (98,  'Drake',       'Bobby',    '98 Iceman Drive',            20, 7, 3, 'bobby.drake@example.com',       'Omega-level mutant who controls ice.'),
    (99,  'Lee',         'Jubilation','99 Jubilee Lane',           20, 7, 3, 'jubilation.lee@example.com',    'Energetic mutant who generates fireworks.'),
    (100, 'Braddock',    'Betsy',    '100 Psylocke Place',         20, 7, 3, 'betsy.braddock@example.com',    'Telepathic ninja and Captain Britain.'),
    -- Clearwater (locality 21, Ontario, Canada)
    (101, 'LeBeau',      'Remy',     '101 Gambit Gardens',         21, 7, 3, 'remy.lebeau@example.com',       'Cajun card-thrower with explosive charm.'),
    (102, 'Darkholme',   'Raven',    '102 Mystique Manor',         21, 7, 3, 'raven.darkholme@example.com',   'Blue shape-shifting mutant spy.'),
    (103, 'Rasputin',    'Piotr',    '103 Colossus Court',         21, 7, 3, 'piotr.rasputin@example.com',    'Gentle giant who transforms into organic steel.'),
    (104, 'Pryde',       'Kitty',    '104 Shadowcat Alley',        21, 7, 3, 'kitty.pryde@example.com',       'Phase-shifting mutant and computer expert.'),
    (105, 'Cassidy',     'Sean',     '105 Banshee Boulevard',      21, 7, 3, 'sean.cassidy@example.com',      'Irish mutant with a sonic scream.'),
    -- Bellevue (locality 22, Quebec, Canada)
    (106, 'Haddock',     'Archibald','106 Marlinspike Hall',       22, 8, 3, 'archibald.haddock@example.com', 'Sea captain and loyal friend of Tintin.'),
    (107, 'Calculus',    'Cuthbert', '107 Cuthbert Court',         22, 8, 3, 'cuthbert.calculus@example.com', 'Absent-minded professor and inventor.'),
    (108, 'Castafiore',  'Bianca',   '108 Diva Drive',             22, 8, 3, 'bianca.castafiore@example.com', 'Celebrated opera diva and friend of Tintin.'),
    (109, 'Dupond',      'Martin',   '109 Detective Drive',        22, 8, 3, 'martin.dupond@example.com',     'Bumbling detective, often wrong but never in doubt.'),
    (110, 'Dupont',      'Pierre',   '110 Detective Drive',        22, 8, 3, 'pierre.dupont@example.com',     'Bumbling detective, twin in confusion with Dupond.'),
    -- Riviere-Sud (locality 23, Quebec, Canada)
    (111, 'Brown',       'Charlie',  '111 Birch Street',           23, 8, 3, 'charlie.brown@example.com',     'Good grief! Lovable blockhead of Peanuts fame.'),
    (112, 'Van Pelt',    'Lucy',     '112 Psychiatric Booth Lane', 23, 8, 3, 'lucy.vanpelt@example.com',      'Crabby but well-meaning psychiatrist at 5 cents.'),
    (113, 'Van Pelt',    'Linus',    '113 Security Blanket Way',   23, 8, 3, 'linus.vanpelt@example.com',     'Philosopher and believer in the Great Pumpkin.'),
    (114, 'Schroeder',   'Franz',    '114 Piano Practice Road',    23, 8, 3, 'franz.schroeder@example.com',   'Beethoven devotee and toy piano prodigy.'),
    (115, 'Franklin',    'Evelyn',   '115 Franklin Court',         23, 8, 3, 'evelyn.franklin@example.com',   'Thoughtful and level-headed member of the gang.'),
    -- Mont-Fleury (locality 24, Quebec, Canada)
    (116, 'Belacqua',    'Lyra',     '116 Jordan College Lane',    24, 8, 3, 'lyra.belacqua@example.com',     'Wild child from Oxford with a truth-telling alethiometer.'),
    (117, 'Parry',       'Will',     '117 Cittagazze Road',        24, 8, 3, 'will.parry@example.com',        'Bearer of the Subtle Knife.'),
    (118, 'Coulter',     'Marisa',   '118 Golden Monkey Way',      24, 8, 3, 'marisa.coulter@example.com',    'Brilliant and ruthless agent of the Magisterium.'),
    (119, 'Asriel',      'Edward',   '119 Svalbard Fortress Road', 24, 8, 3, 'edward.asriel@example.com',     'Explorer lord who bridges worlds.'),
    (120, 'Scoresby',    'Lee',      '120 Aeronaut Avenue',        24, 8, 3, 'lee.scoresby@example.com',      'Texan aeronaut with an armoured polar bear ally.'),
    -- Evergreen (locality 25, British Columbia, Canada)
    (121, 'Strange',     'Stephen',  '177A Bleecker Street',       25, 9, 3, 'stephen.strange@example.com',   'Sorcerer Supreme and master of the mystic arts.'),
    (122, 'Wong',        'Karsang',  '122 Kamar-Taj Court',        25, 9, 3, 'karsang.wong@example.com',      'Master of the mystic arts and librarian.'),
    (123, 'Palmer',      'Christine','123 Metro-General Way',      25, 9, 3, 'christine.palmer@example.com',  'Brilliant surgeon and Stephen Strange''s friend.'),
    (124, 'Mordo',       'Karl',     '124 Ancient One Lane',       25, 9, 3, 'karl.mordo@example.com',        'Former ally of Strange turned zealous adversary.'),
    (125, 'Stanton',     'Zelma',    '125 New York Sanctum Road',  25, 9, 3, 'zelma.stanton@example.com',     'Librarian of the Sanctum Sanctorum.'),
    -- Pinecrest (locality 26, British Columbia, Canada)
    (126, 'Danvers',     'Carol',    '126 Binary Star Boulevard',  26, 9, 3, 'carol.danvers@example.com',     'Cosmic-powered hero and Earth''s mightiest Avenger.'),
    (127, 'Rambeau',     'Monica',   '127 Spectrum Drive',         26, 9, 3, 'monica.rambeau@example.com',    'Energy-shifting hero who embodies the light.'),
    (128, 'Morse',       'Bobbi',    '128 Mockingbird Lane',       26, 9, 3, 'bobbi.morse@example.com',       'Biologist and S.H.I.E.L.D. field agent.'),
    (129, 'Drew',        'Jessica',  '129 Spider-Woman Web',       26, 9, 3, 'jessica.drew@example.com',      'Arachnid-powered spy and S.H.I.E.L.D. agent.'),
    (130, 'Jones',       'Jessica',  '130 Alias Investigations',   26, 9, 3, 'jessica.jones@example.com',     'Hard-boiled private investigator with super strength.'),
    -- Cedar Ridge (locality 27, British Columbia, Canada)
    (131, 'Castle',      'Frank',    '131 Central Park Way',       27, 9, 3, 'frank.castle@example.com',      'One-man war on crime. The Punisher.'),
    (132, 'Murdock',     'Matt',     '132 Hell''s Kitchen Road',   27, 9, 3, 'matt.murdock@example.com',      'Blind lawyer who fights crime at night.'),
    (133, 'Nelson',      'Foggy',    '133 Nelson & Murdock Ave',   27, 9, 3, 'foggy.nelson@example.com',      'Loyal attorney and Matt Murdock''s law partner.'),
    (134, 'Page',        'Karen',    '134 New York Bulletin Way',  27, 9, 3, 'karen.page@example.com',        'Investigative journalist and friend to Daredevil.'),
    (135, 'Temple',      'Claire',   '135 Metro-General Lane',     27, 9, 3, 'claire.temple@example.com',     'Night nurse who patches up street-level heroes.'),
    -- Harbourview (locality 28, New South Wales, Australia)
    (136, 'Bishop',      'Harold',   '28 Ramsay Street',           28, 10, 4, 'harold.bishop@example.com',     'Pillar of the Erinsborough community.'),
    (137, 'Bishop',      'Madge',    '28 Ramsay Street',           28, 10, 4, 'madge.bishop@example.com',      'Spirited matriarch of the Bishop household.'),
    (138, 'Ramsay',      'Scott',    '26 Ramsay Street',           28, 10, 4, 'scott.ramsay@example.com',      'Journalist and neighbourhood romantic lead.'),
    (139, 'Kennedy',     'Karl',     '28 Erinsborough Drive',      28, 10, 4, 'karl.kennedy@example.com',      'Local GP and aspiring rock musician.'),
    -- Sandstone Bay (locality 29, New South Wales, Australia)
    (140, 'Kennedy',     'Susan',    '28 Erinsborough Drive',      29, 10, 4, 'susan.kennedy@example.com',     'School principal and moral compass of the street.'),
    (141, 'Rebecchi',    'Jarrod',   '32 Ramsay Street',           29, 10, 4, 'jarrod.rebecchi@example.com',   'Solicitor known as Toadie to his friends.'),
    (142, 'Scully',      'Steph',    '26 Erinsborough Close',      29, 10, 4, 'steph.scully@example.com',      'Motorcycle enthusiast and local hero.'),
    (143, 'Hoyland',     'Jack',     '22 Ramsay Street',           29, 10, 4, 'jack.hoyland@example.com',      'Former football star turned man of faith.'),
    -- Koalaburg (locality 30, New South Wales, Australia)
    (144, 'Holt',        'Raymond',  '99 Nine-Nine Precinct Ave',  30, 10, 4, 'raymond.holt@example.com',      'Dignified captain of the 99th precinct.'),
    (145, 'Peralta',     'Jake',     '145 Pontiac Drive',          30, 10, 4, 'jake.peralta@example.com',      'Immature but brilliant detective.'),
    (146, 'Santiago',    'Amy',      '146 Binder Boulevard',       30, 10, 4, 'amy.santiago@example.com',      'Rule-following detective and avid list-maker.'),
    (147, 'Diaz',        'Rosa',     '147 Motorcycles Way',        30, 10, 4, 'rosa.diaz@example.com',         'Mysterious and terrifying detective.'),
    -- Fernvale (locality 31, Victoria, Australia)
    (148, 'Morales',     'Miles',    '31 Brooklyn Bridge Road',    31, 11, 4, 'miles.morales@example.com',     'Spider-Man of Earth-1610, Afro-Latino hero.'),
    (149, 'Stacy',       'Gwen',     '149 Spidergwen Way',         31, 11, 4, 'gwen.stacy@example.com',        'Ghost-Spider, police captain''s daughter.'),
    (150, 'Osborn',      'Harry',    '150 Oscorp Tower Road',      31, 11, 4, 'harry.osborn@example.com',      'Peter Parker''s best friend and Oscorp heir.'),
    (151, 'Brant',       'Betty',    '151 Daily Bugle Lane',       31, 11, 4, 'betty.brant@example.com',       'Journalist and Daily Bugle secretary.'),
    -- Goldfields (locality 32, Victoria, Australia)
    (152, 'Power',       'Alex',     '152 Power Pack Place',       32, 11, 4, 'alex.power@example.com',        'Gravity-controlling eldest Power Pack sibling.'),
    (153, 'Power',       'Julie',    '153 Lightspeed Lane',        32, 11, 4, 'julie.power@example.com',       'Lightspeed second sibling of Power Pack.'),
    (154, 'Power',       'Jack',     '154 Mass Master Road',       32, 11, 4, 'jack.power@example.com',        'Mass-manipulating third sibling of Power Pack.'),
    (155, 'Richards',    'Franklin', '155 Baxter Building Blvd',   32, 11, 4, 'franklin.richards@example.com', 'Omega-level reality-warping son of Reed and Sue.'),
    -- Wattlebrook (locality 33, Victoria, Australia)
    (156, 'Roth',        'Rachel',   '156 Titan Tower Rd',         33, 11, 4, 'rachel.roth@example.com',       'Empathic half-demon daughter of Trigon.'),
    (157, 'Anders',      'Koriand',  '157 Starfire Blvd',          33, 11, 4, 'koriand.anders@example.com',    'Tamaranean princess who flies on starbolts.'),
    (158, 'Logan',       'Garfield', '158 Beast Boy Lane',         33, 11, 4, 'garfield.logan@example.com',    'Shape-shifting green-skinned Titan.'),
    (159, 'Stone',       'Victor',   '159 Cyborg Court',           33, 11, 4, 'victor.stone@example.com',      'Half-man half-machine Titan, Booyah!'),
    -- Suncoast (locality 34, Queensland, Australia)
    (160, 'Jeffords',    'Terry',    '160 Nine-Nine Gym Road',     34, 12, 4, 'terry.jeffords@example.com',    'Sergeant Terry Jeffords loves yoghurt and his daughters.'),
    (161, 'Boyle',       'Charles',  '161 Foodie Lane',            34, 12, 4, 'charles.boyle@example.com',     'Sensitive detective and Jake''s devoted best friend.'),
    (162, 'Linetti',     'Gina',     '162 Gina Lane',              34, 12, 4, 'gina.linetti@example.com',      'The human embodiment of unbothered.'),
    (163, 'Hitchcock',   'Don',      '163 Hitchcock Road',         34, 12, 4, 'don.hitchcock@example.com',     'Veteran detective with a nose for snacks.'),
    -- Tropicana (locality 35, Queensland, Australia)
    (164, 'Uzumaki',     'Naruto',   '164 Leaf Village Road',      35, 12, 4, 'naruto.uzumaki@example.com',    'Knucklehead ninja who never gives up his dream.'),
    (165, 'Uchiha',      'Sasuke',   '165 Uchiha Clan Way',        35, 12, 4, 'sasuke.uchiha@example.com',     'Avenger of the Uchiha clan and Naruto''s rival.'),
    (166, 'Haruno',      'Sakura',   '166 Medical Ninja Blvd',     35, 12, 4, 'sakura.haruno@example.com',     'Medic ninja with monstrous strength.'),
    (167, 'Hatake',      'Kakashi',  '167 Copy Ninja Court',       35, 12, 4, 'kakashi.hatake@example.com',    'The Copy Ninja who reads Icha-Icha on patrol.'),
    -- Reefside (locality 36, Queensland, Australia)
    (168, 'Monkey',      'Luffy',    '168 Straw Hat Cove',         36, 12, 4, 'luffy.monkey@example.com',      'Rubber-bodied pirate who will become King of the Pirates.'),
    (169, 'Roronoa',     'Zoro',     '169 Three Sword Way',        36, 12, 4, 'zoro.roronoa@example.com',      'Three-sword style master aiming to be the world''s greatest.'),
    (170, 'Vinsmoke',    'Sanji',    '170 Baratie Restaurant Rd',  36, 12, 4, 'sanji.vinsmoke@example.com',    'Chef and kick-fighting pirate with fiery legs.'),
    (171, 'Nico',        'Robin',    '171 Poneglyph Path',         36, 12, 4, 'nico.robin@example.com',        'Archaeologist who can bloom limbs from any surface.'),
    -- Neuhaven (locality 37, Bavaria, Germany)
    (172, 'Braun',       'Heinrich', '172 Hauptstrasse',           37, 13, 5, 'heinrich.braun@example.com',    'Retired clockmaker with a gift for puzzles.'),
    (173, 'Hoffmann',    'Emma',     '173 Blumenstrasse',          37, 13, 5, 'emma.hoffmann@example.com',     'Florist known for creative arrangements.'),
    (174, 'Fischer',     'Max',      '174 Bachstrasse',            37, 13, 5, 'max.fischer@example.com',       'Local brewer and festival organiser.'),
    (175, 'Weber',       'Anna',     '175 Kirchgasse',             37, 13, 5, 'anna.weber@example.com',        'Village schoolteacher and amateur botanist.'),
    -- Bergdorf (locality 38, Bavaria, Germany)
    (176, 'Mueller',     'Hans',     '176 Dorfstrasse',            38, 13, 5, 'hans.mueller@example.com',      'Innkeeper of the Bergdorf Gasthaus.'),
    (177, 'Schmidt',     'Friedrich','177 Bergweg',                38, 13, 5, 'friedrich.schmidt@example.com', 'Mountain guide and alpine rescue volunteer.'),
    (178, 'Meyer',       'Katharina','178 Rosenweg',               38, 13, 5, 'katharina.meyer@example.com',   'Pastry chef famous for her Baumkuchen.'),
    (179, 'Becker',      'Werner',   '179 Waldstrasse',            38, 13, 5, 'werner.becker@example.com',     'Forester and wildlife conservation officer.'),
    -- Waldheim (locality 39, Bavaria, Germany)
    (180, 'Schaefer',    'Thomas',   '180 Forstweg',               39, 13, 5, 'thomas.schaefer@example.com',   'Lumberjack and woodcarving artisan.'),
    (181, 'Wolf',        'Elsa',     '181 Waldpfad',               39, 13, 5, 'elsa.wolf@example.com',         'Wildlife photographer and nature guide.'),
    (182, 'Richter',     'Bruno',    '182 Tannenstrasse',          39, 13, 5, 'bruno.richter@example.com',     'Retired professor of forest ecology.'),
    (183, 'Klein',       'Marie',    '183 Heideweg',               39, 13, 5, 'marie.klein@example.com',       'Beekeeper and organic honey producer.'),
    -- Steinburg (locality 40, Saxony, Germany)
    (184, 'Stein',       'Johann',   '184 Marktplatz',             40, 14, 5, 'johann.stein@example.com',      'Stonemason who restored the old town wall.'),
    (185, 'Ritter',      'Karl',     '185 Ritterstrasse',          40, 14, 5, 'karl.ritter@example.com',       'Local historian and museum curator.'),
    (186, 'Keller',      'Sophie',   '186 Kellerweg',              40, 14, 5, 'sophie.keller@example.com',     'Wine merchant and festival committee chair.'),
    (187, 'Lehmann',     'Franz',    '187 Lehmannsgasse',          40, 14, 5, 'franz.lehmann@example.com',     'Clockmaker and watchmaker for three generations.'),
    -- Fichtenbach (locality 41, Saxony, Germany)
    (188, 'Herzog',      'Ernst',    '188 Fichtenweg',             41, 14, 5, 'ernst.herzog@example.com',      'Retired engineer and model railway enthusiast.'),
    (189, 'Zimmermann',  'Nina',     '189 Zimmermanngasse',        41, 14, 5, 'nina.zimmermann@example.com',   'Carpenter''s daughter turned architect.'),
    (190, 'Schuster',    'Petra',    '190 Bachgasse',              41, 14, 5, 'petra.schuster@example.com',    'Cobbler and shoemaker in the traditional craft.'),
    (191, 'Lorenz',      'Hans',     '191 Fichtenstrasse',         41, 14, 5, 'hans.lorenz@example.com',       'Postmaster and veteran stamp collector.'),
    -- Heidedorf (locality 42, Saxony, Germany)
    (192, 'Schwarz',     'Dieter',   '192 Heidepfad',              42, 14, 5, 'dieter.schwarz@example.com',    'Sheep farmer on the Saxon heath.'),
    (193, 'Fuchs',       'Renate',   '193 Fuchsgasse',             42, 14, 5, 'renate.fuchs@example.com',      'Herbalist and traditional remedy practitioner.'),
    (194, 'Berger',      'Guenter',  '194 Bergpfad',               42, 14, 5, 'guenter.berger@example.com',    'Cheese maker and dairy farmer.'),
    (195, 'Krause',      'Monika',   '195 Krausenstrasse',         42, 14, 5, 'monika.krause@example.com',     'Librarian and local genealogy researcher.'),
    -- Weinburg (locality 43, Rhineland, Germany)
    (196, 'Mosel',       'Karl',     '196 Weinstrasse',            43, 15, 5, 'karl.mosel@example.com',        'Fifth-generation winemaker on the Mosel slopes.'),
    (197, 'Riesling',    'Helga',    '197 Rieslingweg',            43, 15, 5, 'helga.riesling@example.com',    'Sommelier and wine educator.'),
    (198, 'Sauer',       'Brigitte', '198 Sauertal',               43, 15, 5, 'brigitte.sauer@example.com',    'Innkeeper and regional cuisine specialist.'),
    (199, 'Kraft',       'Werner',   '199 Kraftstrasse',           43, 15, 5, 'werner.kraft@example.com',      'Cooper who makes barrels for the local wineries.'),
    -- Rheintal (locality 44, Rhineland, Germany)
    (200, 'Stein',       'Petra',    '200 Rheinufer',              44, 15, 5, 'petra.stein@example.com',       'Rhine ferry captain for twenty years.'),
    (201, 'Fuchs',       'Wolfgang', '201 Rheingasse',             44, 15, 5, 'wolfgang.fuchs@example.com',    'Fisherman and river ecology advocate.'),
    (202, 'Bauer',       'Elfriede', '202 Winzerweg',              44, 15, 5, 'elfriede.bauer@example.com',    'Vineyard manager and award-winning wine judge.'),
    (203, 'Heinrich',    'Ursula',   '203 Burgstrasse',            44, 15, 5, 'ursula.heinrich@example.com',   'Castle tour guide and medieval history expert.'),
    -- Moselau (locality 45, Rhineland, Germany)
    (204, 'Winzer',      'Georg',    '204 Moselstrasse',           45, 15, 5, 'georg.winzer@example.com',      'Winemaker who pioneered organic viticulture locally.'),
    (205, 'Fluss',       'Christina','205 Moselweg',               45, 15, 5, 'christina.fluss@example.com',   'River boat tour operator on the Moselle.'),
    (206, 'Berg',        'Friedrich','206 Hangweg',                45, 15, 5, 'friedrich.berg@example.com',    'Vineyard owner on the steep Mosel slopes.'),
    (207, 'Tal',         'Anneliese','207 Talstrasse',             45, 15, 5, 'anneliese.tal@example.com',     'Cheese and charcuterie shop owner in the valley.')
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
