-- Migrace 006: Vyčištění testovacího smetí a doplnění realistických dat pro všechny kurzy, termíny, docházku i osvědčení

-- 1. Odstranění dočasných testovacích záznamů a nesmyslných položek
DELETE FROM enrollments
WHERE note IN ('1234', 'rerer', 'tetet');

DELETE FROM teaching_days
WHERE id IN (
    'ecf28a6a-ce8b-45ef-8876-10781c5f8cb6',
    'e99eabca-a987-4d0d-9110-9746da1a2ba8'
);

DELETE FROM course_terms
WHERE id IN (
    '07329bf2-c7c1-453d-ab3e-a03484f97c52',
    '303033f3-0b77-449c-8c6c-d54e5ee22d16',
    '8761a4e2-5a69-4f53-a839-869021653e38',
    'a0d10144-9532-49f6-9aa7-cfb4b98bd740'
);

DELETE FROM students
WHERE email LIKE 'zapsany.%@firma.cz'
   OR email IN ('eva.dvorakova@test.cz', 'jan.novak@seznam.cz');

-- Odstranění případných duplicitních záznamů pro kanonické e-maily před sjednocením ID
DELETE FROM students
WHERE id <> 'c1111111-1111-4111-8111-111111111111'
  AND email = 'jan.novak@firma.cz';

DELETE FROM students
WHERE id <> 'c7777777-7777-4777-8777-777777777777'
  AND email = 'tomas.marny@seznam.cz';

-- 2. Sjednocení a doplnění základních studentů (c1–c12)
INSERT INTO students (id, first_name, last_name, email, phone, organization)
VALUES
    ('c1111111-1111-4111-8111-111111111111', 'Jan', 'Novák', 'jan.novak@firma.cz', '+420 603 111 222', 'Krkonoše Tech s.r.o.'),
    ('c2222222-2222-4222-8222-222222222222', 'Alena', 'Kratochvílová', 'a.kratochvilova@gmail.com', '+420 604 222 333', 'OSVČ'),
    ('c3333333-3333-4333-8333-333333333333', 'Michal', 'Kučera', 'michal.kucera@post.cz', '+420 605 333 444', 'Krkonoše Tech s.r.o.'),
    ('c4444444-4444-4444-8444-444444444444', 'Lenka', 'Burešová', 'lenka.b@centrum.cz', '+420 606 444 555', 'Samoplátce'),
    ('c5555555-5555-4555-8555-555555555555', 'Jakub', 'Veselý', 'jakub.vesely@email.cz', '+420 607 555 666', 'Mladé Buky Ski'),
    ('c6666666-6666-4666-8666-666666666666', 'Kateřina', 'Horáková', 'k.horakova@volny.cz', '+420 608 666 777', 'Nemocnice Trutnov'),
    ('c7777777-7777-4777-8777-777777777777', 'Tomáš', 'Marný', 'tomas.marny@seznam.cz', '+420 603 111 333', 'MěÚ Trutnov'),
    ('c8888888-8888-4888-8888-888888888888', 'Petr', 'Svoboda', 'petr.svoboda@krkonose.cz', '+420 721 445 812', 'Horská služba Krkonoše'),
    ('c9999999-9999-4999-8999-999999999999', 'Veronika', 'Malá', 'veronika.mala@zstrutnov.cz', '+420 732 884 190', 'ZŠ Mládežnická Trutnov'),
    ('caaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Ondřej', 'Dvořák', 'ondrej.dvorak@studio-tu.cz', '+420 774 319 650', 'Studio Podkrkonoší s.r.o.'),
    ('cbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Tereza', 'Novotná', 'tereza.novotna@socialni-tu.cz', '+420 602 918 441', 'Centrum sociální péče Trutnov'),
    ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'Radek', 'Horák', 'radek.horak@it-trutnov.cz', '+420 777 540 218', 'IT Podkrkonoší a.s.')
ON CONFLICT (id) DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    organization = EXCLUDED.organization;

-- 3. Doplnění 4. učebny
INSERT INTO classrooms (id, name, address, capacity)
VALUES (
    '44444444-4444-4444-8444-444444444444',
    'Terénní a praktické středisko Janské Lázně',
    'Obchodní 142, Janské Lázně',
    16
) ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    address = EXCLUDED.address,
    capacity = EXCLUDED.capacity;

-- 4. Doplnění 2 dalších lektorů (celkem 6 lektorů)
INSERT INTO lecturers (id, first_name, last_name, email, phone, specialization)
VALUES
    ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'Martin', 'Marek', 'marek.it@akademietrutnov.cz', '+420 777 567 890', 'Správa Linuxu, počítačové sítě a kybernetická bezpečnost'),
    ('ffffffff-ffff-4fff-8fff-ffffffffffff', 'Klára', 'Horská', 'horska@akademietrutnov.cz', '+420 777 678 901', 'Horská záchrana, speciální pedagogika a vizuální komunikace')
ON CONFLICT (id) DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    specialization = EXCLUDED.specialization;

-- 5. Doplnění termínů pro zbývající kurzy + sjednocení kapacit existujících termínů
UPDATE course_terms
SET capacity = 2
WHERE id = 'a4444444-4444-4444-8444-444444444444';

INSERT INTO course_terms (id, course_id, classroom_id, start_date, end_date, capacity, status)
VALUES
    ('a6666666-6666-4666-8666-666666666666', 'f6e7d123-6789-4012-2345-678901234ef0', '44444444-4444-4444-8444-444444444444', '2027-01-11', '2027-02-19', 16, 'PLANNED'),
    ('a7777777-7777-4777-8777-777777777777', 'a7b8c234-7890-4123-3456-789012345fa1', '22222222-2222-4222-8222-222222222222', '2027-01-18', '2027-03-12', 20, 'PLANNED'),
    ('a8888888-8888-4888-8888-888888888888', 'b8c9d345-8901-4234-4567-890123456ab2', '11111111-1111-4111-8111-111111111111', '2026-11-09', '2026-12-18', 14, 'IN_PROGRESS'),
    ('a9999999-9999-4999-8999-999999999999', 'c9dae456-9012-4345-5678-901234567bc3', '11111111-1111-4111-8111-111111111111', '2027-02-02', '2027-02-26', 14, 'PLANNED')
ON CONFLICT (id) DO NOTHING;

-- Přiřazení lektorů ke všem termínům (M:N)
INSERT INTO term_lecturers (term_id, lecturer_id, role)
VALUES
    ('a6666666-6666-4666-8666-666666666666', 'ffffffff-ffff-4fff-8fff-ffffffffffff', 'lead'),
    ('a7777777-7777-4777-8777-777777777777', 'dddddddd-dddd-4ddd-8ddd-dddddddddddd', 'lead'),
    ('a7777777-7777-4777-8777-777777777777', 'ffffffff-ffff-4fff-8fff-ffffffffffff', 'assistant'),
    ('a8888888-8888-4888-8888-888888888888', 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'lead'),
    ('a8888888-8888-4888-8888-888888888888', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'assistant'),
    ('a9999999-9999-4999-8999-999999999999', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', 'lead'),
    ('a9999999-9999-4999-8999-999999999999', 'ffffffff-ffff-4fff-8fff-ffffffffffff', 'assistant')
ON CONFLICT (term_id, lecturer_id) DO NOTHING;

-- 6. Obnovení a doplnění realistických přihlášek napříč všemi termíny
-- Srovnání přihlášek na Pythonu (a1111111: kap. 3 -> 3 CONFIRMED + 2 WAITLIST)
UPDATE enrollments
SET status = 'WAITLIST', waitlist_position = 2, note = 'Druhý náhradník v řadě'
WHERE id = 'd5555555-5555-4555-8555-555555555555';

INSERT INTO enrollments (id, term_id, student_id, submitted_at, status, waitlist_position, note)
VALUES
    -- Termín Python (a1111111, kap. 3)
    ('d1111111-1111-4111-8111-111111111111', 'a1111111-1111-4111-8111-111111111111', 'c1111111-1111-4111-8111-111111111111', '2026-10-01 08:30:00', 'CONFIRMED', NULL, 'Hradí zaměstnavatel (Jan Novák)'),
    -- Termín Účetnictví probíhající (a2222222, kap. 12)
    ('d7777777-7777-4777-8777-777777777777', 'a2222222-2222-4222-8222-222222222222', 'c1111111-1111-4111-8111-111111111111', '2026-10-05 11:00:00', 'CONFIRMED', NULL, 'Student přihlášen na 2 různé kurzy (Jan Novák)'),
    ('e4444444-4444-4444-8444-444444444444', 'a2222222-2222-4222-8222-222222222222', 'c9999999-9999-4999-8999-999999999999', '2026-10-06 09:30:00', 'CONFIRMED', NULL, 'Školení účetnictví pro příspěvkové organizace'),
    ('e5555555-5555-4555-8555-555555555555', 'a2222222-2222-4222-8222-222222222222', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', '2026-10-07 14:15:00', 'CONFIRMED', NULL, 'Rozšíření kvalifikace'),
    -- Termín Účetnictví dokončený (a5555555, kap. 10)
    ('e3333333-3333-4333-8333-333333333333', 'a5555555-5555-4555-8555-555555555555', 'c1111111-1111-4111-8111-111111111111', '2026-08-14 09:00:00', 'COMPLETED', NULL, 'Absolvoval rekvalifikační program s vyznamenáním (Jan Novák)'),
    -- Termín Digitální marketing (a3333333, kap. 15)
    ('e6666666-6666-4666-8666-666666666666', 'a3333333-3333-4333-8333-333333333333', 'c7777777-7777-4777-8777-777777777777', '2026-10-12 09:00:00', 'CONFIRMED', NULL, 'Propagace městských akcí'),
    ('e7777777-7777-4777-8777-777777777777', 'a3333333-3333-4333-8333-333333333333', 'c8888888-8888-4888-8888-888888888888', '2026-10-13 10:30:00', 'CONFIRMED', NULL, 'Marketing pro horské služby'),
    ('e8888888-8888-4888-8888-888888888888', 'a3333333-3333-4333-8333-333333333333', 'caaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '2026-10-14 13:20:00', 'CONFIRMED', NULL, 'Rozvoj online kampaní'),
    -- Termín Sociální služby (a4444444, kap. 2 -> 2 CONFIRMED + 1 WAITLIST Jan Novák)
    ('e9999999-9999-4999-8999-999999999999', 'a4444444-4444-4444-8444-444444444444', 'c6666666-6666-4666-8666-666666666666', '2026-10-08 08:45:00', 'CONFIRMED', NULL, 'Rekvalifikace zdravotnického personálu'),
    ('eaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'a4444444-4444-4444-8444-444444444444', 'cbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '2026-10-09 10:15:00', 'CONFIRMED', NULL, 'Doporučení zaměstnavatele'),
    ('d8888888-8888-4888-8888-888888888888', 'a4444444-4444-4444-8444-444444444444', 'c1111111-1111-4111-8111-111111111111', '2026-10-10 14:00:00', 'WAITLIST', 1, 'Čekatel v pořadníku náhradníků (Jan Novák)'),
    -- Termín Krkonošský horský průvodce (a6666666, kap. 16)
    ('ebbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'a6666666-6666-4666-8666-666666666666', 'c5555555-5555-4555-8555-555555555555', '2026-11-02 09:00:00', 'CONFIRMED', NULL, 'Zimní hřebenové túry a lavinová prevence'),
    ('eccccccc-cccc-4ccc-8ccc-cccccccccccc', 'a6666666-6666-4666-8666-666666666666', 'c8888888-8888-4888-8888-888888888888', '2026-11-03 11:10:00', 'CONFIRMED', NULL, 'Rozšíření licence průvodce'),
    ('eddddddd-dddd-4ddd-8ddd-dddddddddddd', 'a6666666-6666-4666-8666-666666666666', 'caaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '2026-11-05 15:00:00', 'CONFIRMED', NULL, 'Samoplátce'),
    -- Termín Asistent pedagoga (a7777777, kap. 20)
    ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'a7777777-7777-4777-8777-777777777777', 'c4444444-4444-4444-8444-444444444444', '2026-11-06 09:30:00', 'CONFIRMED', NULL, 'Dotace Úřadu práce Trutnov'),
    ('efffffff-ffff-4fff-8fff-ffffffffffff', 'a7777777-7777-4777-8777-777777777777', 'c9999999-9999-4999-8999-999999999999', '2026-11-07 10:40:00', 'CONFIRMED', NULL, 'Prohloubení kvalifikace na ZŠ'),
    ('f0000001-0000-4000-8000-000000000001', 'a7777777-7777-4777-8777-777777777777', 'cbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '2026-11-08 12:00:00', 'CONFIRMED', NULL, 'Práce s dětmi se SVP'),
    -- Termín Správa sítí & Linux (a8888888, kap. 14)
    ('f0000002-0000-4000-8000-000000000002', 'a8888888-8888-4888-8888-888888888888', 'c3333333-3333-4333-8333-333333333333', '2026-10-20 08:15:00', 'CONFIRMED', NULL, 'Firemní školení Krkonoše Tech'),
    ('f0000003-0000-4000-8000-000000000003', 'a8888888-8888-4888-8888-888888888888', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', '2026-10-21 10:00:00', 'CONFIRMED', NULL, 'Správa firemních firewallů'),
    ('f0000004-0000-4000-8000-000000000004', 'a8888888-8888-4888-8888-888888888888', 'c7777777-7777-4777-8777-777777777777', '2026-10-22 14:25:00', 'CONFIRMED', NULL, 'Kyberbezpečnost pro veřejnou správu'),
    -- Termín Grafický design (a9999999, kap. 14)
    ('f0000005-0000-4000-8000-000000000005', 'a9999999-9999-4999-8999-999999999999', 'c2222222-2222-4222-8222-222222222222', '2026-11-12 09:00:00', 'CONFIRMED', NULL, 'Firemní identita a DTP'),
    ('f0000006-0000-4000-8000-000000000006', 'a9999999-9999-4999-8999-999999999999', 'caaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '2026-11-14 16:10:00', 'CONFIRMED', NULL, 'Figma a vektorová grafika')
ON CONFLICT (id) DO UPDATE SET
    student_id = EXCLUDED.student_id,
    status = EXCLUDED.status,
    waitlist_position = EXCLUDED.waitlist_position,
    note = EXCLUDED.note;

-- 7. Výukové dny pro všechny termíny
INSERT INTO teaching_days (id, term_id, lecturer_id, day_date, hours, topic)
VALUES
    -- Python (a1111111)
    ('f6666666-6666-4666-8666-666666666666', 'a1111111-1111-4111-8111-111111111111', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '2026-11-02', 8, 'Syntaxe Pythonu, datové typy a řídicí struktury'),
    ('f7777777-7777-4777-8777-777777777777', 'a1111111-1111-4111-8111-111111111111', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '2026-11-09', 8, 'Objektově orientované programování a práce se soubory'),
    -- Digitální marketing (a3333333)
    ('f8888888-8888-4888-8888-888888888888', 'a3333333-3333-4333-8333-333333333333', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', '2026-11-10', 8, 'Obsahová strategie a správa sociálních sítí'),
    ('f9999999-9999-4999-8999-999999999999', 'a3333333-3333-4333-8333-333333333333', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', '2026-11-17', 8, 'Výkonnostní kampaně a vyhodnocení konverzí'),
    -- Krkonošský horský průvodce (a6666666)
    ('faaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'a6666666-6666-4666-8666-666666666666', 'ffffffff-ffff-4fff-8fff-ffffffffffff', '2027-01-11', 8, 'Orientace v horském terénu, mapy a GPS navigace'),
    ('fbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'a6666666-6666-4666-8666-666666666666', 'ffffffff-ffff-4fff-8fff-ffffffffffff', '2027-01-18', 8, 'Lavinová prevence a první pomoc v zimních horách'),
    -- Asistent pedagoga (a7777777)
    ('fccccccc-cccc-4ccc-8ccc-cccccccccccc', 'a7777777-7777-4777-8777-777777777777', 'dddddddd-dddd-4ddd-8ddd-dddddddddddd', '2027-01-18', 8, 'Základy speciální pedagogiky a individuální plány'),
    -- Správa sítí & Linux (a8888888)
    ('fddddddd-dddd-4ddd-8ddd-dddddddddddd', 'a8888888-8888-4888-8888-888888888888', 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', '2026-11-09', 8, 'Administrace Linuxu, SSH a správa služeb'),
    ('feeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'a8888888-8888-4888-8888-888888888888', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '2026-11-16', 8, 'Síťová bezpečnost, firewall a automatizace v Pythonu'),
    -- Grafický design (a9999999)
    ('ffffffff-ffff-4fff-8fff-ffffffffffff', 'a9999999-9999-4999-8999-999999999999', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', '2027-02-02', 8, 'Typografie, barevná teorie a tvorba logotypu')
ON CONFLICT (id) DO NOTHING;

-- 8. Docházka pro dokončený termín (a5555555) i probíhající termíny (a2222222, a8888888)
INSERT INTO attendance (teaching_day_id, student_id, is_present, note)
VALUES
    -- Dokončený termín a5555555: Jan Novák 3/3 (100%)
    ('f1111111-1111-4111-8111-111111111111', 'c1111111-1111-4111-8111-111111111111', TRUE, 'Přítomen včas'),
    ('f2222222-2222-4222-8222-222222222222', 'c1111111-1111-4111-8111-111111111111', TRUE, 'Aktivní práce s daňovými doklady'),
    ('f3333333-3333-4333-8333-333333333333', 'c1111111-1111-4111-8111-111111111111', TRUE, 'Závěrečný test 95 %'),
    -- Probíhající termín Účetnictví (a2222222)
    ('f4444444-4444-4444-8444-444444444444', 'c1111111-1111-4111-8111-111111111111', TRUE, 'Přítomen'),
    ('f5555555-5555-4555-8555-555555555555', 'c1111111-1111-4111-8111-111111111111', TRUE, 'Splněno praktické cvičení'),
    ('f4444444-4444-4444-8444-444444444444', 'c6666666-6666-4666-8666-666666666666', TRUE, 'Přítomna'),
    ('f5555555-5555-4555-8555-555555555555', 'c6666666-6666-4666-8666-666666666666', FALSE, 'Omluvena – směna v nemocnici'),
    ('f4444444-4444-4444-8444-444444444444', 'c9999999-9999-4999-8999-999999999999', TRUE, 'Přítomna'),
    ('f5555555-5555-4555-8555-555555555555', 'c9999999-9999-4999-8999-999999999999', TRUE, 'Přítomna'),
    ('f4444444-4444-4444-8444-444444444444', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', TRUE, 'Přítomen'),
    ('f5555555-5555-4555-8555-555555555555', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', TRUE, 'Přítomen'),
    -- Probíhající termín Správa sítí & Linux (a8888888)
    ('fddddddd-dddd-4ddd-8ddd-dddddddddddd', 'c3333333-3333-4333-8333-333333333333', TRUE, 'Přítomen – konfigurace SSH'),
    ('feeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'c3333333-3333-4333-8333-333333333333', TRUE, 'Úspěšný firewall lab'),
    ('fddddddd-dddd-4ddd-8ddd-dddddddddddd', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', TRUE, 'Přítomen'),
    ('feeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'cccccccc-cccc-4ccc-8ccc-cccccccccccc', TRUE, 'Přítomen'),
    ('fddddddd-dddd-4ddd-8ddd-dddddddddddd', 'c7777777-7777-4777-8777-777777777777', TRUE, 'Přítomen'),
    ('feeeeeee-eeee-4eee-8eee-eeeeeeeeeeee', 'c7777777-7777-4777-8777-777777777777', FALSE, 'Omluven – jednání MěÚ')
ON CONFLICT (teaching_day_id, student_id) DO UPDATE SET
    is_present = EXCLUDED.is_present,
    note = EXCLUDED.note;

-- 9. Zajištění osvědčení AT-2026-0003 pro Jana Nováka
INSERT INTO certificate_counter (year, last_seq) VALUES (2026, 3)
ON CONFLICT (year) DO UPDATE SET last_seq = GREATEST(certificate_counter.last_seq, 3);

INSERT INTO certificates (id, enrollment_id, student_id, term_id, certificate_number, issue_date, attendance_rate, has_waiver, waiver_reason)
VALUES (
    'c0000003-0000-4000-8000-000000000003',
    'e3333333-3333-4333-8333-333333333333',
    'c1111111-1111-4111-8111-111111111111',
    'a5555555-5555-4555-8555-555555555555',
    'AT-2026-0003',
    '2026-09-30',
    100.00,
    FALSE,
    NULL
) ON CONFLICT (id) DO NOTHING;
