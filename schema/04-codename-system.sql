-- 04-codename-system.sql
-- Memorable two-word handles derived from a deterministic hash of stable
-- attributes. Storage, not math, makes the mapping bidirectional: codenames
-- are materialized in a UNIQUE-indexed `code` column populated by a
-- BEFORE INSERT trigger. Stable inputs (id + creation timestamp) ensure
-- the codename survives row renames.
--
-- Generator: sha256(stable_input) -> first byte mod adj count picks
-- adjective; second byte mod noun count picks noun. Built-in PG sha256()
-- (no pgcrypto extension dependency).

-- Wordlist storage. (kind, position) is the lookup key.
CREATE TABLE IF NOT EXISTS house.codename_wordlist (
  kind     text    NOT NULL CHECK (kind IN ('adj', 'noun')),
  position integer NOT NULL,
  word     text    NOT NULL,
  source   text    NOT NULL,
  PRIMARY KEY (kind, position),
  UNIQUE (kind, word)
);

-- 108 adjectives from Docker's namesgenerator (Apache 2.0,
-- github.com/moby/moby v25.0.0 pkg/namesgenerator/names-generator.go).
INSERT INTO house.codename_wordlist (kind, position, word, source) VALUES
  ('adj',   0, 'admiring',       'docker_namesgenerator'),
  ('adj',   1, 'adoring',        'docker_namesgenerator'),
  ('adj',   2, 'affectionate',   'docker_namesgenerator'),
  ('adj',   3, 'agitated',       'docker_namesgenerator'),
  ('adj',   4, 'amazing',        'docker_namesgenerator'),
  ('adj',   5, 'angry',          'docker_namesgenerator'),
  ('adj',   6, 'awesome',        'docker_namesgenerator'),
  ('adj',   7, 'beautiful',      'docker_namesgenerator'),
  ('adj',   8, 'blissful',       'docker_namesgenerator'),
  ('adj',   9, 'bold',           'docker_namesgenerator'),
  ('adj',  10, 'boring',         'docker_namesgenerator'),
  ('adj',  11, 'brave',          'docker_namesgenerator'),
  ('adj',  12, 'busy',           'docker_namesgenerator'),
  ('adj',  13, 'charming',       'docker_namesgenerator'),
  ('adj',  14, 'clever',         'docker_namesgenerator'),
  ('adj',  15, 'compassionate',  'docker_namesgenerator'),
  ('adj',  16, 'competent',      'docker_namesgenerator'),
  ('adj',  17, 'condescending',  'docker_namesgenerator'),
  ('adj',  18, 'confident',      'docker_namesgenerator'),
  ('adj',  19, 'cool',           'docker_namesgenerator'),
  ('adj',  20, 'cranky',         'docker_namesgenerator'),
  ('adj',  21, 'crazy',          'docker_namesgenerator'),
  ('adj',  22, 'dazzling',       'docker_namesgenerator'),
  ('adj',  23, 'determined',     'docker_namesgenerator'),
  ('adj',  24, 'distracted',     'docker_namesgenerator'),
  ('adj',  25, 'dreamy',         'docker_namesgenerator'),
  ('adj',  26, 'eager',          'docker_namesgenerator'),
  ('adj',  27, 'ecstatic',       'docker_namesgenerator'),
  ('adj',  28, 'elastic',        'docker_namesgenerator'),
  ('adj',  29, 'elated',         'docker_namesgenerator'),
  ('adj',  30, 'elegant',        'docker_namesgenerator'),
  ('adj',  31, 'eloquent',       'docker_namesgenerator'),
  ('adj',  32, 'epic',           'docker_namesgenerator'),
  ('adj',  33, 'exciting',       'docker_namesgenerator'),
  ('adj',  34, 'fervent',        'docker_namesgenerator'),
  ('adj',  35, 'festive',        'docker_namesgenerator'),
  ('adj',  36, 'flamboyant',     'docker_namesgenerator'),
  ('adj',  37, 'focused',        'docker_namesgenerator'),
  ('adj',  38, 'friendly',       'docker_namesgenerator'),
  ('adj',  39, 'frosty',         'docker_namesgenerator'),
  ('adj',  40, 'funny',          'docker_namesgenerator'),
  ('adj',  41, 'gallant',        'docker_namesgenerator'),
  ('adj',  42, 'gifted',         'docker_namesgenerator'),
  ('adj',  43, 'goofy',          'docker_namesgenerator'),
  ('adj',  44, 'gracious',       'docker_namesgenerator'),
  ('adj',  45, 'great',          'docker_namesgenerator'),
  ('adj',  46, 'happy',          'docker_namesgenerator'),
  ('adj',  47, 'hardcore',       'docker_namesgenerator'),
  ('adj',  48, 'heuristic',      'docker_namesgenerator'),
  ('adj',  49, 'hopeful',        'docker_namesgenerator'),
  ('adj',  50, 'hungry',         'docker_namesgenerator'),
  ('adj',  51, 'infallible',     'docker_namesgenerator'),
  ('adj',  52, 'inspiring',      'docker_namesgenerator'),
  ('adj',  53, 'intelligent',    'docker_namesgenerator'),
  ('adj',  54, 'interesting',    'docker_namesgenerator'),
  ('adj',  55, 'jolly',          'docker_namesgenerator'),
  ('adj',  56, 'jovial',         'docker_namesgenerator'),
  ('adj',  57, 'keen',           'docker_namesgenerator'),
  ('adj',  58, 'kind',           'docker_namesgenerator'),
  ('adj',  59, 'laughing',       'docker_namesgenerator'),
  ('adj',  60, 'loving',         'docker_namesgenerator'),
  ('adj',  61, 'lucid',          'docker_namesgenerator'),
  ('adj',  62, 'magical',        'docker_namesgenerator'),
  ('adj',  63, 'modest',         'docker_namesgenerator'),
  ('adj',  64, 'musing',         'docker_namesgenerator'),
  ('adj',  65, 'mystifying',     'docker_namesgenerator'),
  ('adj',  66, 'naughty',        'docker_namesgenerator'),
  ('adj',  67, 'nervous',        'docker_namesgenerator'),
  ('adj',  68, 'nice',           'docker_namesgenerator'),
  ('adj',  69, 'nifty',          'docker_namesgenerator'),
  ('adj',  70, 'nostalgic',      'docker_namesgenerator'),
  ('adj',  71, 'objective',      'docker_namesgenerator'),
  ('adj',  72, 'optimistic',     'docker_namesgenerator'),
  ('adj',  73, 'peaceful',       'docker_namesgenerator'),
  ('adj',  74, 'pedantic',       'docker_namesgenerator'),
  ('adj',  75, 'pensive',        'docker_namesgenerator'),
  ('adj',  76, 'practical',      'docker_namesgenerator'),
  ('adj',  77, 'priceless',      'docker_namesgenerator'),
  ('adj',  78, 'quirky',         'docker_namesgenerator'),
  ('adj',  79, 'quizzical',      'docker_namesgenerator'),
  ('adj',  80, 'recursing',      'docker_namesgenerator'),
  ('adj',  81, 'relaxed',        'docker_namesgenerator'),
  ('adj',  82, 'reverent',       'docker_namesgenerator'),
  ('adj',  83, 'romantic',       'docker_namesgenerator'),
  ('adj',  84, 'sad',            'docker_namesgenerator'),
  ('adj',  85, 'serene',         'docker_namesgenerator'),
  ('adj',  86, 'sharp',          'docker_namesgenerator'),
  ('adj',  87, 'silly',          'docker_namesgenerator'),
  ('adj',  88, 'sleepy',         'docker_namesgenerator'),
  ('adj',  89, 'stoic',          'docker_namesgenerator'),
  ('adj',  90, 'strange',        'docker_namesgenerator'),
  ('adj',  91, 'stupefied',      'docker_namesgenerator'),
  ('adj',  92, 'suspicious',     'docker_namesgenerator'),
  ('adj',  93, 'sweet',          'docker_namesgenerator'),
  ('adj',  94, 'tender',         'docker_namesgenerator'),
  ('adj',  95, 'thirsty',        'docker_namesgenerator'),
  ('adj',  96, 'trusting',       'docker_namesgenerator'),
  ('adj',  97, 'unruffled',      'docker_namesgenerator'),
  ('adj',  98, 'upbeat',         'docker_namesgenerator'),
  ('adj',  99, 'vibrant',        'docker_namesgenerator'),
  ('adj', 100, 'vigilant',       'docker_namesgenerator'),
  ('adj', 101, 'vigorous',       'docker_namesgenerator'),
  ('adj', 102, 'wizardly',       'docker_namesgenerator'),
  ('adj', 103, 'wonderful',      'docker_namesgenerator'),
  ('adj', 104, 'xenodochial',    'docker_namesgenerator'),
  ('adj', 105, 'youthful',       'docker_namesgenerator'),
  ('adj', 106, 'zealous',        'docker_namesgenerator'),
  ('adj', 107, 'zen',            'docker_namesgenerator')
ON CONFLICT DO NOTHING;

-- 236 nouns from Docker's namesgenerator.
INSERT INTO house.codename_wordlist (kind, position, word, source) VALUES
  ('noun',   0, 'agnesi', 'docker_namesgenerator'),       ('noun',   1, 'albattani', 'docker_namesgenerator'),
  ('noun',   2, 'allen', 'docker_namesgenerator'),        ('noun',   3, 'almeida', 'docker_namesgenerator'),
  ('noun',   4, 'antonelli', 'docker_namesgenerator'),    ('noun',   5, 'archimedes', 'docker_namesgenerator'),
  ('noun',   6, 'ardinghelli', 'docker_namesgenerator'),  ('noun',   7, 'aryabhata', 'docker_namesgenerator'),
  ('noun',   8, 'austin', 'docker_namesgenerator'),       ('noun',   9, 'babbage', 'docker_namesgenerator'),
  ('noun',  10, 'banach', 'docker_namesgenerator'),       ('noun',  11, 'banzai', 'docker_namesgenerator'),
  ('noun',  12, 'bardeen', 'docker_namesgenerator'),      ('noun',  13, 'bartik', 'docker_namesgenerator'),
  ('noun',  14, 'bassi', 'docker_namesgenerator'),        ('noun',  15, 'beaver', 'docker_namesgenerator'),
  ('noun',  16, 'bell', 'docker_namesgenerator'),         ('noun',  17, 'benz', 'docker_namesgenerator'),
  ('noun',  18, 'bhabha', 'docker_namesgenerator'),       ('noun',  19, 'bhaskara', 'docker_namesgenerator'),
  ('noun',  20, 'black', 'docker_namesgenerator'),        ('noun',  21, 'blackburn', 'docker_namesgenerator'),
  ('noun',  22, 'blackwell', 'docker_namesgenerator'),    ('noun',  23, 'bohr', 'docker_namesgenerator'),
  ('noun',  24, 'booth', 'docker_namesgenerator'),        ('noun',  25, 'borg', 'docker_namesgenerator'),
  ('noun',  26, 'bose', 'docker_namesgenerator'),         ('noun',  27, 'bouman', 'docker_namesgenerator'),
  ('noun',  28, 'boyd', 'docker_namesgenerator'),         ('noun',  29, 'brahmagupta', 'docker_namesgenerator'),
  ('noun',  30, 'brattain', 'docker_namesgenerator'),     ('noun',  31, 'brown', 'docker_namesgenerator'),
  ('noun',  32, 'buck', 'docker_namesgenerator'),         ('noun',  33, 'burnell', 'docker_namesgenerator'),
  ('noun',  34, 'cannon', 'docker_namesgenerator'),       ('noun',  35, 'carson', 'docker_namesgenerator'),
  ('noun',  36, 'cartwright', 'docker_namesgenerator'),   ('noun',  37, 'carver', 'docker_namesgenerator'),
  ('noun',  38, 'cerf', 'docker_namesgenerator'),         ('noun',  39, 'chandrasekhar', 'docker_namesgenerator'),
  ('noun',  40, 'chaplygin', 'docker_namesgenerator'),    ('noun',  41, 'chatelet', 'docker_namesgenerator'),
  ('noun',  42, 'chatterjee', 'docker_namesgenerator'),   ('noun',  43, 'chaum', 'docker_namesgenerator'),
  ('noun',  44, 'chebyshev', 'docker_namesgenerator'),    ('noun',  45, 'clarke', 'docker_namesgenerator'),
  ('noun',  46, 'cohen', 'docker_namesgenerator'),        ('noun',  47, 'colden', 'docker_namesgenerator'),
  ('noun',  48, 'cori', 'docker_namesgenerator'),         ('noun',  49, 'cray', 'docker_namesgenerator'),
  ('noun',  50, 'curie', 'docker_namesgenerator'),        ('noun',  51, 'curran', 'docker_namesgenerator'),
  ('noun',  52, 'darwin', 'docker_namesgenerator'),       ('noun',  53, 'davinci', 'docker_namesgenerator'),
  ('noun',  54, 'dewdney', 'docker_namesgenerator'),      ('noun',  55, 'dhawan', 'docker_namesgenerator'),
  ('noun',  56, 'diffie', 'docker_namesgenerator'),       ('noun',  57, 'dijkstra', 'docker_namesgenerator'),
  ('noun',  58, 'dirac', 'docker_namesgenerator'),        ('noun',  59, 'driscoll', 'docker_namesgenerator'),
  ('noun',  60, 'dubinsky', 'docker_namesgenerator'),     ('noun',  61, 'easley', 'docker_namesgenerator'),
  ('noun',  62, 'edison', 'docker_namesgenerator'),       ('noun',  63, 'einstein', 'docker_namesgenerator'),
  ('noun',  64, 'elbakyan', 'docker_namesgenerator'),     ('noun',  65, 'elgamal', 'docker_namesgenerator'),
  ('noun',  66, 'elion', 'docker_namesgenerator'),        ('noun',  67, 'ellis', 'docker_namesgenerator'),
  ('noun',  68, 'engelbart', 'docker_namesgenerator'),    ('noun',  69, 'euclid', 'docker_namesgenerator'),
  ('noun',  70, 'euler', 'docker_namesgenerator'),        ('noun',  71, 'faraday', 'docker_namesgenerator'),
  ('noun',  72, 'feistel', 'docker_namesgenerator'),      ('noun',  73, 'fermat', 'docker_namesgenerator'),
  ('noun',  74, 'fermi', 'docker_namesgenerator'),        ('noun',  75, 'feynman', 'docker_namesgenerator'),
  ('noun',  76, 'franklin', 'docker_namesgenerator'),     ('noun',  77, 'gagarin', 'docker_namesgenerator'),
  ('noun',  78, 'galileo', 'docker_namesgenerator'),      ('noun',  79, 'galois', 'docker_namesgenerator'),
  ('noun',  80, 'ganguly', 'docker_namesgenerator'),      ('noun',  81, 'gates', 'docker_namesgenerator'),
  ('noun',  82, 'gauss', 'docker_namesgenerator'),        ('noun',  83, 'germain', 'docker_namesgenerator'),
  ('noun',  84, 'goldberg', 'docker_namesgenerator'),     ('noun',  85, 'goldstine', 'docker_namesgenerator'),
  ('noun',  86, 'goldwasser', 'docker_namesgenerator'),   ('noun',  87, 'golick', 'docker_namesgenerator'),
  ('noun',  88, 'goodall', 'docker_namesgenerator'),      ('noun',  89, 'gould', 'docker_namesgenerator'),
  ('noun',  90, 'greider', 'docker_namesgenerator'),      ('noun',  91, 'grothendieck', 'docker_namesgenerator'),
  ('noun',  92, 'haibt', 'docker_namesgenerator'),        ('noun',  93, 'hamilton', 'docker_namesgenerator'),
  ('noun',  94, 'haslett', 'docker_namesgenerator'),      ('noun',  95, 'hawking', 'docker_namesgenerator'),
  ('noun',  96, 'heisenberg', 'docker_namesgenerator'),   ('noun',  97, 'hellman', 'docker_namesgenerator'),
  ('noun',  98, 'hermann', 'docker_namesgenerator'),      ('noun',  99, 'herschel', 'docker_namesgenerator'),
  ('noun', 100, 'hertz', 'docker_namesgenerator'),        ('noun', 101, 'heyrovsky', 'docker_namesgenerator'),
  ('noun', 102, 'hodgkin', 'docker_namesgenerator'),      ('noun', 103, 'hofstadter', 'docker_namesgenerator'),
  ('noun', 104, 'hoover', 'docker_namesgenerator'),       ('noun', 105, 'hopper', 'docker_namesgenerator'),
  ('noun', 106, 'hugle', 'docker_namesgenerator'),        ('noun', 107, 'hypatia', 'docker_namesgenerator'),
  ('noun', 108, 'ishizaka', 'docker_namesgenerator'),     ('noun', 109, 'jackson', 'docker_namesgenerator'),
  ('noun', 110, 'jang', 'docker_namesgenerator'),         ('noun', 111, 'jemison', 'docker_namesgenerator'),
  ('noun', 112, 'jennings', 'docker_namesgenerator'),     ('noun', 113, 'jepsen', 'docker_namesgenerator'),
  ('noun', 114, 'johnson', 'docker_namesgenerator'),      ('noun', 115, 'joliot', 'docker_namesgenerator'),
  ('noun', 116, 'jones', 'docker_namesgenerator'),        ('noun', 117, 'kalam', 'docker_namesgenerator'),
  ('noun', 118, 'kapitsa', 'docker_namesgenerator'),      ('noun', 119, 'kare', 'docker_namesgenerator'),
  ('noun', 120, 'keldysh', 'docker_namesgenerator'),      ('noun', 121, 'keller', 'docker_namesgenerator'),
  ('noun', 122, 'kepler', 'docker_namesgenerator'),       ('noun', 123, 'khayyam', 'docker_namesgenerator'),
  ('noun', 124, 'khorana', 'docker_namesgenerator'),      ('noun', 125, 'kilby', 'docker_namesgenerator'),
  ('noun', 126, 'kirch', 'docker_namesgenerator'),        ('noun', 127, 'knuth', 'docker_namesgenerator'),
  ('noun', 128, 'kowalevski', 'docker_namesgenerator'),   ('noun', 129, 'lalande', 'docker_namesgenerator'),
  ('noun', 130, 'lamarr', 'docker_namesgenerator'),       ('noun', 131, 'lamport', 'docker_namesgenerator'),
  ('noun', 132, 'leakey', 'docker_namesgenerator'),       ('noun', 133, 'leavitt', 'docker_namesgenerator'),
  ('noun', 134, 'lederberg', 'docker_namesgenerator'),    ('noun', 135, 'lehmann', 'docker_namesgenerator'),
  ('noun', 136, 'lewin', 'docker_namesgenerator'),        ('noun', 137, 'lichterman', 'docker_namesgenerator'),
  ('noun', 138, 'liskov', 'docker_namesgenerator'),       ('noun', 139, 'lovelace', 'docker_namesgenerator'),
  ('noun', 140, 'lumiere', 'docker_namesgenerator'),      ('noun', 141, 'mahavira', 'docker_namesgenerator'),
  ('noun', 142, 'margulis', 'docker_namesgenerator'),     ('noun', 143, 'matsumoto', 'docker_namesgenerator'),
  ('noun', 144, 'maxwell', 'docker_namesgenerator'),      ('noun', 145, 'mayer', 'docker_namesgenerator'),
  ('noun', 146, 'mccarthy', 'docker_namesgenerator'),     ('noun', 147, 'mcclintock', 'docker_namesgenerator'),
  ('noun', 148, 'mclaren', 'docker_namesgenerator'),      ('noun', 149, 'mclean', 'docker_namesgenerator'),
  ('noun', 150, 'mcnulty', 'docker_namesgenerator'),      ('noun', 151, 'meitner', 'docker_namesgenerator'),
  ('noun', 152, 'mendel', 'docker_namesgenerator'),       ('noun', 153, 'mendeleev', 'docker_namesgenerator'),
  ('noun', 154, 'meninsky', 'docker_namesgenerator'),     ('noun', 155, 'merkle', 'docker_namesgenerator'),
  ('noun', 156, 'mestorf', 'docker_namesgenerator'),      ('noun', 157, 'mirzakhani', 'docker_namesgenerator'),
  ('noun', 158, 'montalcini', 'docker_namesgenerator'),   ('noun', 159, 'moore', 'docker_namesgenerator'),
  ('noun', 160, 'morse', 'docker_namesgenerator'),        ('noun', 161, 'moser', 'docker_namesgenerator'),
  ('noun', 162, 'murdock', 'docker_namesgenerator'),      ('noun', 163, 'napier', 'docker_namesgenerator'),
  ('noun', 164, 'nash', 'docker_namesgenerator'),         ('noun', 165, 'neumann', 'docker_namesgenerator'),
  ('noun', 166, 'newton', 'docker_namesgenerator'),       ('noun', 167, 'nightingale', 'docker_namesgenerator'),
  ('noun', 168, 'nobel', 'docker_namesgenerator'),        ('noun', 169, 'noether', 'docker_namesgenerator'),
  ('noun', 170, 'northcutt', 'docker_namesgenerator'),    ('noun', 171, 'noyce', 'docker_namesgenerator'),
  ('noun', 172, 'panini', 'docker_namesgenerator'),       ('noun', 173, 'pare', 'docker_namesgenerator'),
  ('noun', 174, 'pascal', 'docker_namesgenerator'),       ('noun', 175, 'pasteur', 'docker_namesgenerator'),
  ('noun', 176, 'payne', 'docker_namesgenerator'),        ('noun', 177, 'perlman', 'docker_namesgenerator'),
  ('noun', 178, 'pike', 'docker_namesgenerator'),         ('noun', 179, 'poincare', 'docker_namesgenerator'),
  ('noun', 180, 'poitras', 'docker_namesgenerator'),      ('noun', 181, 'proskuriakova', 'docker_namesgenerator'),
  ('noun', 182, 'ptolemy', 'docker_namesgenerator'),      ('noun', 183, 'raman', 'docker_namesgenerator'),
  ('noun', 184, 'ramanujan', 'docker_namesgenerator'),    ('noun', 185, 'rhodes', 'docker_namesgenerator'),
  ('noun', 186, 'ride', 'docker_namesgenerator'),         ('noun', 187, 'ritchie', 'docker_namesgenerator'),
  ('noun', 188, 'robinson', 'docker_namesgenerator'),     ('noun', 189, 'roentgen', 'docker_namesgenerator'),
  ('noun', 190, 'rosalind', 'docker_namesgenerator'),     ('noun', 191, 'rubin', 'docker_namesgenerator'),
  ('noun', 192, 'saha', 'docker_namesgenerator'),         ('noun', 193, 'sammet', 'docker_namesgenerator'),
  ('noun', 194, 'sanderson', 'docker_namesgenerator'),    ('noun', 195, 'satoshi', 'docker_namesgenerator'),
  ('noun', 196, 'shamir', 'docker_namesgenerator'),       ('noun', 197, 'shannon', 'docker_namesgenerator'),
  ('noun', 198, 'shaw', 'docker_namesgenerator'),         ('noun', 199, 'shirley', 'docker_namesgenerator'),
  ('noun', 200, 'shockley', 'docker_namesgenerator'),     ('noun', 201, 'shtern', 'docker_namesgenerator'),
  ('noun', 202, 'sinoussi', 'docker_namesgenerator'),     ('noun', 203, 'snyder', 'docker_namesgenerator'),
  ('noun', 204, 'solomon', 'docker_namesgenerator'),      ('noun', 205, 'spence', 'docker_namesgenerator'),
  ('noun', 206, 'stonebraker', 'docker_namesgenerator'),  ('noun', 207, 'sutherland', 'docker_namesgenerator'),
  ('noun', 208, 'swanson', 'docker_namesgenerator'),      ('noun', 209, 'swartz', 'docker_namesgenerator'),
  ('noun', 210, 'swirles', 'docker_namesgenerator'),      ('noun', 211, 'taussig', 'docker_namesgenerator'),
  ('noun', 212, 'tesla', 'docker_namesgenerator'),        ('noun', 213, 'tharp', 'docker_namesgenerator'),
  ('noun', 214, 'thompson', 'docker_namesgenerator'),     ('noun', 215, 'torvalds', 'docker_namesgenerator'),
  ('noun', 216, 'tu', 'docker_namesgenerator'),           ('noun', 217, 'turing', 'docker_namesgenerator'),
  ('noun', 218, 'varahamihira', 'docker_namesgenerator'), ('noun', 219, 'vaughan', 'docker_namesgenerator'),
  ('noun', 220, 'villani', 'docker_namesgenerator'),      ('noun', 221, 'visvesvaraya', 'docker_namesgenerator'),
  ('noun', 222, 'volhard', 'docker_namesgenerator'),      ('noun', 223, 'wescoff', 'docker_namesgenerator'),
  ('noun', 224, 'wilbur', 'docker_namesgenerator'),       ('noun', 225, 'wiles', 'docker_namesgenerator'),
  ('noun', 226, 'williams', 'docker_namesgenerator'),     ('noun', 227, 'williamson', 'docker_namesgenerator'),
  ('noun', 228, 'wilson', 'docker_namesgenerator'),       ('noun', 229, 'wing', 'docker_namesgenerator'),
  ('noun', 230, 'wozniak', 'docker_namesgenerator'),      ('noun', 231, 'wright', 'docker_namesgenerator'),
  ('noun', 232, 'wu', 'docker_namesgenerator'),           ('noun', 233, 'yalow', 'docker_namesgenerator'),
  ('noun', 234, 'yonath', 'docker_namesgenerator'),       ('noun', 235, 'zhukovsky', 'docker_namesgenerator')
ON CONFLICT DO NOTHING;

-- Generator. IMMUTABLE so the planner caches; uses built-in sha256.
-- First byte of digest mod adjective count picks the adjective; second byte
-- mod noun count picks the noun. Mod-by-cardinality keeps the function
-- correct as the wordlist grows.
CREATE OR REPLACE FUNCTION house.generate_codename(stable_input text)
RETURNS text
LANGUAGE plpgsql
IMMUTABLE
AS $func$
DECLARE
  digest_bytes bytea;
  byte_a       integer;
  byte_b       integer;
  adj_count    integer;
  noun_count   integer;
  adj_word     text;
  noun_word    text;
BEGIN
  digest_bytes := sha256(stable_input::bytea);
  byte_a       := get_byte(digest_bytes, 0);
  byte_b       := get_byte(digest_bytes, 1);

  SELECT COUNT(*) INTO adj_count  FROM house.codename_wordlist WHERE kind = 'adj';
  SELECT COUNT(*) INTO noun_count FROM house.codename_wordlist WHERE kind = 'noun';

  IF adj_count = 0 OR noun_count = 0 THEN
    RAISE EXCEPTION 'house.codename_wordlist is empty (adj=%, noun=%)', adj_count, noun_count;
  END IF;

  SELECT word INTO adj_word
    FROM house.codename_wordlist
   WHERE kind = 'adj' AND position = (byte_a % adj_count);

  SELECT word INTO noun_word
    FROM house.codename_wordlist
   WHERE kind = 'noun' AND position = (byte_b % noun_count);

  RETURN adj_word || '_' || noun_word;
END;
$func$;

-- Apply to phase_state. Stable input = id::text || ':' || created_at::text.
ALTER TABLE house.phase_state
  ADD COLUMN IF NOT EXISTS code text;

UPDATE house.phase_state
   SET code = house.generate_codename(id::text || ':' || created_at::text)
 WHERE code IS NULL;

ALTER TABLE house.phase_state
  ALTER COLUMN code SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS idx_phase_state_code
  ON house.phase_state (code);

CREATE OR REPLACE FUNCTION house.codename_phase_state_trigger()
RETURNS trigger
LANGUAGE plpgsql
AS $trig$
BEGIN
  IF NEW.code IS NULL THEN
    NEW.code := house.generate_codename(NEW.id::text || ':' || NEW.created_at::text);
  END IF;
  RETURN NEW;
END;
$trig$;

DROP TRIGGER IF EXISTS trg_codename_phase_state ON house.phase_state;
CREATE TRIGGER trg_codename_phase_state
  BEFORE INSERT ON house.phase_state
  FOR EACH ROW
  EXECUTE FUNCTION house.codename_phase_state_trigger();
