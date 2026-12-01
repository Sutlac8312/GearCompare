-- Sentetik test verisi: 100 gerçek ürün modeli × 5 örnek mağaza × 500 gün = 250.000 fiyat kaydı.
-- Katalog ile fiyat/hesap şemaları kurulduktan sonra dosyayı SQL script olarak çalıştırın.
USE gearcompare_v2;
SET NAMES utf8mb4;
SET @seed_previous_time_zone = @@session.time_zone;
SET time_zone = '+00:00';

DROP TEMPORARY TABLE IF EXISTS gc_seed_numbers, gc_seed_products, gc_seed_offers, gc_seed_legacy;

CREATE TEMPORARY TABLE gc_seed_numbers (
    n SMALLINT PRIMARY KEY
) ENGINE = InnoDB;

INSERT INTO gc_seed_numbers (n)
WITH RECURSIVE day_numbers AS (
    SELECT 0 AS n
    UNION ALL
    SELECT n + 1 FROM day_numbers WHERE n < 499
)
SELECT n FROM day_numbers;

-- n değerleri önceki örnek kataloğa karşılık gelir. Ürün ve teklif kimlikleri korunur.
CREATE TEMPORARY TABLE gc_seed_products (
    n SMALLINT PRIMARY KEY,
    slug VARCHAR(255) GENERATED ALWAYS AS (CONCAT('gc-demo-', LPAD(n, 3, '0'))) STORED UNIQUE,
    category_code VARCHAR(255) GENERATED ALWAYS AS (
        ELT(MOD(n - 1, 6) + 1, 'electro', 'acoustic', 'classical', 'bass', 'amp', 'pedal')
    ) STORED,
    image_url VARCHAR(255) GENERATED ALWAYS AS (
        CONCAT('assets/', ELT(MOD(n - 1, 6) + 1, 'strat', 'acoustic', 'classical', 'bass', 'katana', 'overdrive'), '.jpg')
    ) STORED,
    brand_name VARCHAR(255) NOT NULL,
    model_name VARCHAR(255) NOT NULL,
    manufacturer_url VARCHAR(512) NOT NULL,
    string_count SMALLINT,
    scale_length_mm DECIMAL(6,2),
    fret_count SMALLINT,
    body_wood VARCHAR(120),
    top_wood VARCHAR(120),
    rated_power_w DECIMAL(7,2),
    speaker_in DECIMAL(4,2),
    speaker_qty SMALLINT,
    effect_type VARCHAR(24),
    signal_type VARCHAR(12)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_0900_as_cs;

SET @gc_fender = 'https://fr.fender.com/collections/player-ii-series';
SET @gc_pacifica = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/electric-guitars/pacifica/specs.html';
SET @gc_fg = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/acoustic-guitars/fg-series/fg-800/specs.html';
SET @gc_c = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/classical-nylon-guitars/c-cx/specs.html';
SET @gc_cg = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/classical-nylon-guitars/cg-cgx/specs.html';
SET @gc_trbx = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/electric-basses/trbx/specs.html';
SET @gc_bb = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/electric-basses/bb-2017/specs.html';
SET @gc_katana = 'https://www.boss.info/uk/categories/amplifiers/katana/';
SET @gc_mini = 'https://www.boss.info/jp/products/katana-mini/';
SET @gc_mini_x = 'https://www.boss.info/us/products/katana-mini_x/';
SET @gc_thr = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/guitar-amps/thr/specs.html';
SET @gc_thr_ii = 'https://usa.yamaha.com/musical-instruments/guitars-basses-amps/products/guitar-amps/thr-ii/specs.html';

-- Elektro gitar
INSERT INTO gc_seed_products (n, brand_name, model_name, manufacturer_url, string_count, scale_length_mm, fret_count, body_wood)
VALUES
    (1, 'Fender', 'Player II Telecaster', @gc_fender, 6, NULL, NULL, NULL),
    (7, 'Fender', 'Player II Stratocaster HSS', @gc_fender, 6, NULL, NULL, NULL),
    (13, 'Fender', 'Player II Telecaster HH', @gc_fender, 6, NULL, NULL, NULL),
    (19, 'Fender', 'Player II Jazzmaster', @gc_fender, 6, NULL, NULL, NULL),
    (25, 'Fender', 'Player II Jaguar', @gc_fender, 6, NULL, NULL, NULL),
    (31, 'Fender', 'Player II Mustang', @gc_fender, 6, NULL, NULL, NULL),
    (37, 'Yamaha', 'PAC112V', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (43, 'Yamaha', 'PAC012', @gc_pacifica, 6, 648, 22, 'Maun'),
    (49, 'Yamaha', 'PAC112J', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (55, 'Yamaha', 'PAC112VM', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (61, 'Yamaha', 'PAC120H', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (67, 'Yamaha', 'PAC311H', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (73, 'Yamaha', 'PAC611H', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (79, 'Yamaha', 'PAC212VFM', @gc_pacifica, 6, 648, 22, 'Kızılağaç ve akçaağaç kaplama'),
    (85, 'Yamaha', 'PAC612VII', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (91, 'Yamaha', 'PACP12', @gc_pacifica, 6, 648, 22, 'Kızılağaç'),
    (97, 'Yamaha', 'PACS+12', @gc_pacifica, 6, 648, 22, 'Kızılağaç');

-- Akustik gitar
INSERT INTO gc_seed_products (n, brand_name, model_name, manufacturer_url, string_count, scale_length_mm, top_wood)
VALUES
    (2, 'Yamaha', 'FG800', @gc_fg, 6, 650, 'Masif ladin'),
    (8, 'Yamaha', 'FG820', @gc_fg, 6, 650, 'Masif ladin'),
    (14, 'Yamaha', 'FG830', @gc_fg, 6, 650, 'Masif ladin'),
    (20, 'Yamaha', 'FG840', @gc_fg, 6, 650, 'Masif ladin'),
    (26, 'Yamaha', 'FG850', @gc_fg, 6, 650, 'Masif maun'),
    (32, 'Yamaha', 'FG820-12', @gc_fg, 12, 634, 'Masif ladin'),
    (38, 'Yamaha', 'FG820L', @gc_fg, 6, 650, 'Masif ladin'),
    (44, 'Yamaha', 'FG800M', @gc_fg, 6, 650, 'Masif ladin'),
    (50, 'Yamaha', 'FS800', @gc_fg, 6, 634, 'Masif ladin'),
    (56, 'Yamaha', 'FS820', @gc_fg, 6, 634, 'Masif ladin'),
    (62, 'Yamaha', 'FS830', @gc_fg, 6, 634, 'Masif ladin'),
    (68, 'Yamaha', 'FS850', @gc_fg, 6, 634, 'Masif maun'),
    (74, 'Yamaha', 'FGX800C', @gc_fg, 6, 650, 'Masif ladin'),
    (80, 'Yamaha', 'FGX820C', @gc_fg, 6, 650, 'Masif ladin'),
    (86, 'Yamaha', 'FGX830C', @gc_fg, 6, 650, 'Masif ladin'),
    (92, 'Yamaha', 'FSX820C', @gc_fg, 6, 634, 'Masif ladin'),
    (98, 'Yamaha', 'FSX830C', @gc_fg, 6, 634, 'Masif ladin');

-- Klasik gitar
INSERT INTO gc_seed_products (n, brand_name, model_name, manufacturer_url, string_count, scale_length_mm, top_wood)
VALUES
    (3, 'Yamaha', 'C40II', @gc_c, 6, 650, 'Ladin'),
    (9, 'Yamaha', 'CG102', @gc_cg, 6, 650, 'Ladin'),
    (15, 'Yamaha', 'CG122MC', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (21, 'Yamaha', 'CG122MS', @gc_cg, 6, 650, 'Masif ladin'),
    (27, 'Yamaha', 'CG142C', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (33, 'Yamaha', 'CG142S', @gc_cg, 6, 650, 'Masif ladin'),
    (39, 'Yamaha', 'CG162C', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (45, 'Yamaha', 'CG162S', @gc_cg, 6, 650, 'Masif ladin'),
    (51, 'Yamaha', 'CG182C', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (57, 'Yamaha', 'CG182S', @gc_cg, 6, 650, 'Masif ladin'),
    (63, 'Yamaha', 'CG192C', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (69, 'Yamaha', 'CG192S', @gc_cg, 6, 650, 'Masif Avrupa ladini'),
    (75, 'Yamaha', 'CG142SH', @gc_cg, 6, 650, 'Masif ladin'),
    (81, 'Yamaha', 'CG142CH', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (87, 'Yamaha', 'CGX122MC', @gc_cg, 6, 650, 'Masif batı kızıl sediri'),
    (93, 'Yamaha', 'CGX122MS', @gc_cg, 6, 650, 'Masif ladin'),
    (99, 'Yamaha', 'CGX102', @gc_cg, 6, 650, 'Ladin');

-- Bas gitar
INSERT INTO gc_seed_products (n, brand_name, model_name, manufacturer_url, string_count, scale_length_mm, body_wood)
VALUES
    (4, 'Yamaha', 'TRBX174', @gc_trbx, 4, 863.6, 'Maun'),
    (10, 'Yamaha', 'TRBX174EW', @gc_trbx, 4, 863.6, 'Maun ve egzotik ağaç kaplama'),
    (16, 'Yamaha', 'TRBX304', @gc_trbx, 4, 863.6, 'Maun'),
    (22, 'Yamaha', 'TRBX305', @gc_trbx, 5, 863.6, 'Maun'),
    (28, 'Yamaha', 'TRBX504', @gc_trbx, 4, 863.6, 'Maun'),
    (34, 'Yamaha', 'TRBX505', @gc_trbx, 5, 863.6, 'Maun'),
    (40, 'Yamaha', 'TRBX604FM', @gc_trbx, 4, 863.6, 'Dalgalı akçaağaç ve kızılağaç'),
    (46, 'Yamaha', 'TRBX605FM', @gc_trbx, 5, 863.6, 'Dalgalı akçaağaç ve kızılağaç'),
    (52, 'Yamaha', 'BB234', @gc_bb, 4, 863.6, 'Kızılağaç'),
    (58, 'Yamaha', 'BB235', @gc_bb, 5, 863.6, 'Kızılağaç'),
    (64, 'Yamaha', 'BB434', @gc_bb, 4, 863.6, 'Kızılağaç'),
    (70, 'Yamaha', 'BB434M', @gc_bb, 4, 863.6, 'Kızılağaç'),
    (76, 'Yamaha', 'BB435', @gc_bb, 5, 863.6, 'Kızılağaç'),
    (82, 'Yamaha', 'BB734A', @gc_bb, 4, 863.6, 'Kızılağaç ve akçaağaç'),
    (88, 'Yamaha', 'BB735A', @gc_bb, 5, 863.6, 'Kızılağaç ve akçaağaç'),
    (94, 'Yamaha', 'BBP34', @gc_bb, 4, 863.6, 'Kızılağaç ve akçaağaç'),
    (100, 'Yamaha', 'BBP35', @gc_bb, 5, 863.6, 'Kızılağaç ve akçaağaç');

-- Amfi
INSERT INTO gc_seed_products (n, brand_name, model_name, manufacturer_url, rated_power_w, speaker_in, speaker_qty)
VALUES
    (5, 'BOSS', 'Katana-50 Gen 3', @gc_katana, 50, 12, 1),
    (11, 'BOSS', 'Katana-50 EX Gen 3', @gc_katana, 50, NULL, NULL),
    (17, 'BOSS', 'Katana-100 Gen 3', @gc_katana, 100, 12, 1),
    (23, 'BOSS', 'Katana-100/212 Gen 3', @gc_katana, 100, 12, 2),
    (29, 'BOSS', 'Katana Artist Gen 3', @gc_katana, 100, 12, 1),
    (35, 'BOSS', 'Katana-25', @gc_katana, 25, NULL, NULL),
    (41, 'BOSS', 'Katana-Mini', @gc_mini, 7, NULL, NULL),
    (47, 'BOSS', 'Katana-Mini X', @gc_mini_x, 10, NULL, NULL),
    (53, 'Yamaha', 'THR10', @gc_thr, 10, 3.15, 2),
    (59, 'Yamaha', 'THR5', @gc_thr, 10, 3.15, 2),
    (65, 'Yamaha', 'THR10C', @gc_thr, 10, 3.15, 2),
    (71, 'Yamaha', 'THR10X', @gc_thr, 10, 3.15, 2),
    (77, 'Yamaha', 'THR5A', @gc_thr, 10, 3.15, 2),
    (83, 'Yamaha', 'THR10II', @gc_thr_ii, 20, 3.1, 2),
    (89, 'Yamaha', 'THR10II Wireless', @gc_thr_ii, 20, 3.1, 2),
    (95, 'Yamaha', 'THR30II Wireless', @gc_thr_ii, 30, 3.5, 2);

-- Efekt pedalı
INSERT INTO gc_seed_products (n, brand_name, model_name, manufacturer_url, effect_type, signal_type)
VALUES
    (6, 'BOSS', 'SD-1 Super OverDrive', 'https://www.boss.info/us/products/sd-1/', 'OVERDRIVE', NULL),
    (12, 'BOSS', 'DS-1 Distortion', 'https://www.boss.info/us/products/ds-1/', 'DISTORTION', NULL),
    (18, 'BOSS', 'BD-2 Blues Driver', 'https://www.boss.info/us/products/bd-2/', 'OVERDRIVE', NULL),
    (24, 'BOSS', 'DD-8 Digital Delay', 'https://www.boss.info/us/products/dd-8/', 'DELAY', 'DIGITAL'),
    (30, 'BOSS', 'RV-6 Reverb', 'https://www.boss.info/us/products/rv-6/', 'REVERB', NULL),
    (36, 'BOSS', 'CH-1 Super Chorus', 'https://www.boss.info/us/products/ch-1/', 'MODULATION', NULL),
    (42, 'BOSS', 'CE-5 Chorus Ensemble', 'https://www.boss.info/us/products/ce-5/', 'MODULATION', NULL),
    (48, 'BOSS', 'GE-7 Equalizer', 'https://www.boss.info/us/products/ge-7/', 'EQ', NULL),
    (54, 'BOSS', 'MT-2 Metal Zone', 'https://www.boss.info/us/products/mt-2/', 'DISTORTION', NULL),
    (60, 'BOSS', 'TR-2 Tremolo', 'https://www.boss.info/us/products/tr-2/', 'MODULATION', NULL),
    (66, 'BOSS', 'CS-3 Compression Sustainer', 'https://www.boss.info/us/products/cs-3/', 'DYNAMICS', NULL),
    (72, 'BOSS', 'BF-3 Flanger', 'https://www.boss.info/us/products/bf-3/', 'MODULATION', NULL),
    (78, 'BOSS', 'PH-3 Phase Shifter', 'https://www.boss.info/us/products/ph-3/', 'MODULATION', NULL),
    (84, 'BOSS', 'FZ-5 Fuzz', 'https://www.boss.info/us/products/fz-5/', 'FUZZ', NULL),
    (90, 'BOSS', 'OD-3 OverDrive', 'https://www.boss.info/us/products/od-3/', 'OVERDRIVE', NULL),
    (96, 'BOSS', 'DD-3T Digital Delay', 'https://www.boss.info/us/products/dd-3t/', 'DELAY', 'DIGITAL');

CREATE TEMPORARY TABLE gc_seed_offers (
    product_id BIGINT NOT NULL,
    store_id BIGINT NOT NULL,
    last_price DECIMAL(12,2) NOT NULL,
    last_day DATETIME NOT NULL,
    phase SMALLINT NOT NULL,
    PRIMARY KEY (product_id, store_id)
) ENGINE = InnoDB;

CREATE TEMPORARY TABLE gc_seed_legacy (
    product_id BIGINT PRIMARY KEY,
    n SMALLINT NOT NULL
) ENGINE = InnoDB;

START TRANSACTION;

INSERT INTO brand (name)
SELECT DISTINCT brand_name FROM gc_seed_products
ON DUPLICATE KEY UPDATE name = brand.name;

INSERT INTO category (code, name, product_type)
VALUES ('electro', 'Elektro gitar', 'GUITAR'), ('acoustic', 'Akustik gitar', 'GUITAR'),
       ('classical', 'Klasik gitar', 'GUITAR'), ('bass', 'Bas gitar', 'GUITAR'),
       ('amp', 'Amfi', 'AMPLIFIER'), ('pedal', 'Efekt pedalı', 'PEDAL')
ON DUPLICATE KEY UPDATE code = category.code;

-- Yalnızca eski sentetik yer tutucuları dönüştür. Sitede eklenmiş ürünler ve mevcut fiyatlar korunur.
INSERT INTO gc_seed_legacy (product_id, n)
SELECT p.product_id, s.n
FROM product p
JOIN gc_seed_products s ON s.slug = p.slug
JOIN category c ON c.category_id = p.category_id AND c.code = s.category_code
JOIN brand b ON b.brand_id = p.brand_id AND b.name = CONCAT('GC Demo ', MOD(s.n - 1, 4) + 1)
WHERE p.model_name = CONCAT(c.name, ' ', LPAD(s.n, 3, '0'))
  AND p.manufacturer_url IS NULL
  AND (p.description = 'Fiyat geçmişi testi için üretilmiş sentetik ürün.' OR p.description IS NULL);

UPDATE product p
JOIN gc_seed_legacy legacy ON legacy.product_id = p.product_id
JOIN gc_seed_products s ON s.n = legacy.n
JOIN brand b ON b.name = s.brand_name
SET p.brand_id = b.brand_id, p.model_name = s.model_name, p.manufacturer_url = s.manufacturer_url,
    p.description = 'Mağaza fiyatları ve fiyat geçmişi sentetik örnek veridir.'
WHERE p.manufacturer_url IS NULL AND p.model_name <> s.model_name;

-- Eski seed'in tahmini manyetik ve hoparlör satırlarını kaldır. Ürün, teklif ve geçmiş satırları kalır.
DELETE gp FROM guitar_pickup gp
JOIN gc_seed_legacy legacy ON legacy.product_id = gp.product_id
JOIN gc_seed_products s ON s.n = legacy.n
WHERE gp.pickup_no = 1 AND gp.position = 'BRIDGE' AND gp.model_name IS NULL
  AND gp.pickup_type = IF(s.category_code = 'bass', 'Split-coil', 'Humbucker');

DELETE speaker FROM amplifier_speaker speaker
JOIN gc_seed_legacy legacy ON legacy.product_id = speaker.product_id
JOIN amplifier a ON a.product_id = speaker.product_id
WHERE speaker.quantity = 1 AND speaker.diameter_in = IF(a.rated_power_w <= 25, 8, 12);

UPDATE guitar g
JOIN gc_seed_legacy legacy ON legacy.product_id = g.product_id
JOIN gc_seed_products s ON s.n = legacy.n
SET g.string_count = s.string_count, g.body_wood = s.body_wood, g.top_wood = s.top_wood,
    g.fret_count = s.fret_count, g.scale_length_mm = s.scale_length_mm, g.electronics_type = NULL
WHERE s.string_count IS NOT NULL;

UPDATE amplifier a
JOIN gc_seed_legacy legacy ON legacy.product_id = a.product_id
JOIN gc_seed_products s ON s.n = legacy.n
SET a.amp_type = 'MODELING', a.form_factor = 'COMBO', a.rated_power_w = s.rated_power_w,
    a.channel_count = NULL, a.has_headphone_out = NULL
WHERE s.rated_power_w IS NOT NULL;

UPDATE pedal effect
JOIN gc_seed_legacy legacy ON legacy.product_id = effect.product_id
JOIN gc_seed_products s ON s.n = legacy.n
SET effect.effect_type = s.effect_type, effect.signal_type = s.signal_type,
    effect.input_mode = NULL, effect.output_mode = NULL, effect.adapter_supply_type = NULL,
    effect.adapter_voltage_v = NULL
WHERE s.effect_type IS NOT NULL;

INSERT INTO product (brand_id, category_id, product_type, model_name, slug, description, image_url, manufacturer_url)
SELECT b.brand_id, c.category_id, c.product_type, s.model_name, s.slug,
       'Mağaza fiyatları ve fiyat geçmişi sentetik örnek veridir.', s.image_url, s.manufacturer_url
FROM gc_seed_products s
JOIN category c ON c.code = s.category_code
JOIN brand b ON b.name = s.brand_name
WHERE NOT EXISTS (SELECT 1 FROM product p WHERE p.slug = s.slug);

INSERT INTO guitar (product_id, string_count, body_wood, top_wood, fret_count, scale_length_mm)
SELECT p.product_id, s.string_count, s.body_wood, s.top_wood, s.fret_count, s.scale_length_mm
FROM gc_seed_products s
JOIN product p ON p.slug = s.slug AND p.product_type = 'GUITAR'
WHERE NOT EXISTS (SELECT 1 FROM guitar g WHERE g.product_id = p.product_id);

INSERT INTO amplifier (product_id, amp_type, form_factor, rated_power_w)
SELECT p.product_id, 'MODELING', 'COMBO', s.rated_power_w
FROM gc_seed_products s
JOIN product p ON p.slug = s.slug AND p.product_type = 'AMPLIFIER'
WHERE NOT EXISTS (SELECT 1 FROM amplifier a WHERE a.product_id = p.product_id);

INSERT INTO amplifier_speaker (product_id, diameter_in, quantity)
SELECT a.product_id, s.speaker_in, s.speaker_qty
FROM gc_seed_products s
JOIN product p ON p.slug = s.slug
JOIN amplifier a ON a.product_id = p.product_id AND a.form_factor = 'COMBO'
WHERE s.speaker_in IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM amplifier_speaker speaker WHERE speaker.product_id = a.product_id);

INSERT INTO pedal (product_id, effect_type, signal_type)
SELECT p.product_id, s.effect_type, s.signal_type
FROM gc_seed_products s
JOIN product p ON p.slug = s.slug AND p.product_type = 'PEDAL'
WHERE NOT EXISTS (SELECT 1 FROM pedal effect WHERE effect.product_id = p.product_id);

INSERT INTO store (name)
SELECT CONCAT('GC Demo Mağaza ', n + 1)
FROM gc_seed_numbers
WHERE n < 5
ON DUPLICATE KEY UPDATE name = store.name;

-- Ürünün oluşturulduğu UTC gününü kullanarak tekrar çalıştırmada tarihleri sabit tut.
INSERT INTO gc_seed_offers (product_id, store_id, last_price, last_day, phase)
SELECT p.product_id, s.store_id,
       CASE p.product_type WHEN 'GUITAR' THEN 12000 WHEN 'AMPLIFIER' THEN 8000 ELSE 2500 END
           + 73.37 * demo.n + 187.50 * (store_number.n + 1),
       DATE(p.created_at), MOD(7 * demo.n + 11 * store_number.n, 23)
FROM gc_seed_products demo
JOIN product p ON p.slug = demo.slug
CROSS JOIN gc_seed_numbers store_number
JOIN store s ON s.name = CONCAT('GC Demo Mağaza ', store_number.n + 1)
WHERE store_number.n < 5;

INSERT INTO offer (product_id, store_id, current_price, price_updated_at)
SELECT seed.product_id, seed.store_id, seed.last_price, seed.last_day
FROM gc_seed_offers seed
WHERE NOT EXISTS (
    SELECT 1 FROM offer o WHERE o.product_id = seed.product_id AND o.store_id = seed.store_id
);

-- n = 0 için fiyat, offer.current_price ile birebir eşleşir.
INSERT INTO price_history (offer_id, recorded_at, price)
SELECT o.offer_id, DATE_SUB(seed.last_day, INTERVAL days.n DAY),
       seed.last_price - 0.65 * days.n + 7.25 * (MOD(19 * days.n + seed.phase, 23) - seed.phase)
FROM gc_seed_offers seed
JOIN offer o ON o.product_id = seed.product_id AND o.store_id = seed.store_id
CROSS JOIN gc_seed_numbers days
WHERE NOT EXISTS (
    SELECT 1 FROM price_history h
    WHERE h.offer_id = o.offer_id AND h.recorded_at = DATE_SUB(seed.last_day, INTERVAL days.n DAY)
);

COMMIT;

SELECT COUNT(DISTINCT seed.product_id) AS urun_sayisi,
       COUNT(DISTINCT seed.store_id) AS magaza_sayisi,
       COUNT(DISTINCT o.offer_id) AS teklif_sayisi,
       COUNT(*) AS fiyat_kaydi_sayisi
FROM gc_seed_offers seed
JOIN offer o ON o.product_id = seed.product_id AND o.store_id = seed.store_id
JOIN price_history h ON h.offer_id = o.offer_id
CROSS JOIN gc_seed_numbers days
WHERE h.recorded_at = DATE_SUB(seed.last_day, INTERVAL days.n DAY);

DROP TEMPORARY TABLE gc_seed_numbers, gc_seed_products, gc_seed_offers, gc_seed_legacy;
SET time_zone = @seed_previous_time_zone;
