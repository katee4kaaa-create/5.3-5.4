Часть 1. Создание структуры БД и управление данными
1. Создание базы данных и таблиц со связями
Включает создание всех пяти таблиц, ограничений целостности и связи 1:1 между визитами и чеками.
 Создание базы данных
CREATE DATABASE beauty_salon_db;
USE beauty_salon_db;

 1. Справочникмастеров
CREATE TABLE masters (
id_master VARCHAR(50) PRIMARY KEY,
fio_master VARCHAR(255) NOT NULL,
phone_master VARCHAR(50) UNIQUE NOT NULL,
percent_master INT DEFAULT 40 CHECK (percent_master BETWEEN 0 AND 100)
);

 2. Справочник клиентов
CREATE TABLE clients (
id_client VARCHAR(50) PRIMARY KEY,
fio_client VARCHAR(255) NOT NULL,
phone_client VARCHAR(50) UNIQUE NOT NULL
);

 3. Справочникуслуг
CREATE TABLE services (
id_service VARCHAR(50) PRIMARY KEY,
name_service VARCHAR(255) NOT NULL,
duration_service INT DEFAULT 30 CHECK (duration_service> 0),
base_price DECIMAL(10, 2) NOT NULL CHECK (base_price> 0)
);

 4. Журнал записи на визиты (Составной ПК)
CREATE TABLE visits_records (
id_client VARCHAR(50),
id_master VARCHAR(50),
visit_date DATE NOT NULL,
visit_time TIME NOT NULL,
id_serviceVARCHAR(50) NOT NULL,
final_price DECIMAL(10, 2) NOT NULL CHECK (final_price> 0),
    PRIMARY KEY (id_client, id_master, visit_date, visit_time),
    FOREIGN KEY (id_client) REFERENCES clients(id_client),
    FOREIGN KEY (id_master) REFERENCES masters(id_master),
    FOREIGN KEY (id_service) REFERENCES services(id_service)
);

 5. Учет чеков в кассе (Связь 1:1 через UNIQUE)
CREATE TABLE cashbox_receipts (
id_receipt VARCHAR(50) PRIMARY KEY,
id_client VARCHAR(50) NOT NULL,
id_master VARCHAR(50) NOT NULL,
visit_date DATE NOT NULL,
visit_time TIME NOT NULL,
payment_type VARCHAR(50) DEFAULT 'Карта' NOT NULL CHECK (payment_type IN ('Карта', 'Наличные', 'СБП')),
master_bonusDECIMAL(10, 2) NOT NULL CHECK (master_bonus>= 0),
net_profit DECIMAL(10, 2) NOT NULL,
    CONSTRAINT uq_visit_receipt UNIQUE (id_client, id_master, visit_date, visit_time),
    FOREIGN KEY (id_client, id_master, visit_date, visit_time) REFERENCES visits_records(id_client, id_master, visit_date, visit_time)
);
2. Изменение структуры таблиц (ALTER TABLE)
Добавим системное поле даты регистрации для клиента и индекс для ускорения поиска.
 Добавление нового столбца даты регистрации клиента
ALTER TABLE clients ADD COLUMN registration_date DATE DEFAULT (CURRENT_DATE);

 Добавление индекса для быстрого поиска по ФИО мастера
ALTER TABLE masters ADD INDEX idx_fio_master (fio_master);
Используйте код с осторожностью.
3. Вставка тестовых записей (INSERT INTO)
Заполнение демонстрационными данными для последующих запросов.
 Заполнение мастеров
INSERT INTO masters (id_master, fio_master, phone_master, percent_master) VALUES
('M001', 'Иванов Иван Иванович', '+7 (912) 000-11-22', 40),
('M002', 'Петрова Анна Сергеевна', '+7 (922) 111-22-33', 50),
('M003', 'Сидорова Елена Петровна', '+7 (900) 222-33-44', 30);

 Заполнение клиентов
INSERT INTO clients (id_client, fio_client, phone_client) VALUES
('C0001', 'Кузнецов Олег Игоревич', '+7 (999) 555-44-33'),
('C0002', 'Смирнова Ольга Владимировна', '+7 (988) 444-33-22'),
('C0003', 'Попова Мария Александровна', '+7 (977) 333-22-11');

 Заполнение услуг
INSERT INTO services (id_service, name_service, duration_service, base_price) VALUES
('У-01', 'Мужская стрижка', 30, 1000.00),
('У-02', 'Женское окрашивание', 120, 5000.00),
('У-03', 'Маникюр с покрытием', 60, 2000.00);

 Заполнение визитов
INSERT INTO visits_records (id_client, id_master, visit_date, visit_time, id_service, final_price) VALUES
('C0001', 'M001', '2026-10-25', '10:00:00', 'У-01', 1000.00),
('C0002', 'M002', '2026-10-25', '12:00:00', 'У-02', 4500.00),  Со скидкой
('C0003', 'M002', '2026-10-26', '15:00:00', 'У-02', 5000.00),
('C0001', 'M003', '2026-10-26', '18:00:00', 'У-03', 2000.00);
 Расчетбонуса: final_price * percent_master / 100
 Расчет прибыли: final_price - master_bonus - себестоимость материалов (условно 10% от базы)
INSERT INTO cashbox_receipts (id_receipt, id_client, id_master, visit_date, visit_time, payment_type, master_bonus, net_profit) VALUES
('ЧК-00001', 'C0001', 'M001', '2026-10-25', '10:00:00', 'Карта', 400.00, 500.00),
('ЧК-00002', 'C0002', 'M002', '2026-10-25', '12:00:00', 'СБП', 2250.00, 1750.00),
('ЧК-00003', 'C0003', 'M002', '2026-10-26', '15:00:00', 'Наличные', 2500.00, 2000.00),
('ЧК-00004', 'C0001', 'M003', '2026-10-26', '18:00:00', 'Карта', 600.00, 1200.00);
Используйте код с осторожностью.
4. Обновление и удаление записей (UPDATE, DELETE)
 Обновление: изменение номера телефона клиента при смене контактов
UPDATE clients 
SET phone_client = '+7 (999) 000-00-00' 
WHERE id_client = 'C0001';

 Удаление: демонстрация удаления записи (для корректности удаляем несуществующий тестовый визит)
DELETE FROM visits_records
WHERE id_client = 'C0003' AND visit_date = '2020-01-01';
5. Создание пользователей и управление правами (GRANT)
Ограничение прав согласно бизнес-ролям из ЛР №1: Администратор работает с оперативными таблицами, Директор контролирует финансы.
Создание пользователя Администратор
CREATE USER 'administrator_salon'@'localhost' IDENTIFIED BY 'AdminPass123!';
Администратор может вносить записи, клиентов, услуги и пробивать чеки
GRANT SELECT, INSERT, UPDATE ON beauty_salon_db.clients TO 'administrator_salon'@'localhost';
GRANT SELECT, INSERT, UPDATE ON beauty_salon_db.visits_records TO 'administrator_salon'@'localhost';
GRANT SELECT, INSERT ON beauty_salon_db.cashbox_receipts TO 'administrator_salon'@'localhost';

 СозданиепользователяДиректор
CREATE USER 'director_salon'@'localhost' IDENTIFIED BY 'DirectorPass777!';
 Директор имеет полные права на чтение, изменение прайсов и просмотр всей аналитики
GRANT ALL PRIVILEGES ON beauty_salon_db.* TO 'director_salon'@'localhost';
FLUSH PRIVILEGES;
6. Выгрузка метаданных таблиц (DESCRIBE)
Команды для формирования структуры отчета.
DESCRIBE masters;
DESCRIBE clients;
DESCRIBE services;
DESCRIBE visits_records;
DESCRIBE cashbox_receipts;
Дополнительная вставка
INSERT INTO masters (id_master, fio_master, phone_master, percent_master) VALUES
('M003', 'Сидорова Елена Викторовна', '+7 (999) 333-44-55', 45),
('M004', 'Козлов Дмитрий Андреевич', '+7 (999) 444-55-66', 35);
INSERT INTO clients (id_client, fio_client, phone_client) VALUES
('C0003', 'Волкова Мария Александровна', '+7 (912) 888-99-00'),
('C0004', 'Соколов Артем Игоревич', '+7 (913) 111-00-22'),
('C0005', 'Морозова Дарья Сергеевна', '+7 (914) 222-33-44');

INSERT INTO services (id_service, name_service, duration_service, base_price) VALUES
('S-03', 'Маникюр с покрытием гель-лак', 90, 2500.00),
('S-04', 'Укладка вечерняя', 60, 3000.00),
('S-05', 'Стрижка бороды и усов', 30, 1000.00);
INSERT INTO visits_records (id_visits_records, id_client, id_master, id_service, visit_date, visit_time, discount_price) VALUES
(1003, 'C0003', 'M003', 'S-03', '2026-10-26', '11:00:00', 2500.00),  Без скидки
(1004, 'C0004', 'M004', 'S-05', '2026-10-26', '13:30:00', 900.00),  Скидка 10%
(1005, 'C0005', 'M003', 'S-04', '2026-10-27', '16:00:00', 2700.00);  Скидка 10%
INSERT INTO cashbox_receipts (id_receipt, id_visits_records, payment_type, master_bonus, net_profit) VALUES
('RC-00003', 1003, 'СБП', 1125.00, 1075.00),       2500 * 45% = 1125; расходники условно 300
('RC-00004', 1004, 'Карта', 315.00, 485.00),        900 * 35% = 315; расходники условно 100
('RC-00005', 1005, 'Наличные', 1215.00, 1185.00);   2700 * 45% = 1215; расходники условно 300
Часть 2. Запросы к базе данных (SELECT)
1. Неявное соединение таблиц (WHERE + ORDER BY)
Вывод фио клиентов, даты и типа оплаты
SELECT 
visits_records.id_visits_records AS ID_visits,
clients.fio_client AS Client,
cashbox_receipts.payment_type AS Type,
visits_records.visit_date AS Date
FROM
visits_records,
clients,
cashbox_receipts
WHERE
visits_records.id_client = clients.id_client
ORDER BY
visits_records.visit_date DESC
2. Явное соединение таблиц (JOIN)
Вывод фио клиентов и дата и время записей
SELECT
visits_records.visit_date AS Date,
visits_records.visit_time AS time,
clients.fio_client as fio_clients
FROM
visits_records
INNER JOIN
clients on visits_records.id_client = clients.id_client
3. Запрос с агрегирующими операциями (SUM, AVG, COUNT, MAX, MIN)
Общая финансовая статистика по работе кассы салона за всё время.
SELECT 
COUNT(cashbox_receipts.id_receipt) AS Всего_оплаченных_визитов, 
SUM(cashbox_receipts.net_profit) AS Общая_чистая_прибыль, 
AVG(cashbox_receipts.net_profit) AS Средняя_прибыль_с_одного_чека, 
MAX(cashbox_receipts.net_profit) AS Максимальная_прибыль_за_визит, 
MIN(cashbox_receipts.net_profit) ASМинимальная_прибыль_за_визит
FROM
cashbox_receipts;
4. Группировка (GROUP BY) и фильтрация результатов (HAVING)
Аналитический отчет для директора: расчет суммарной выручки и бонусов по каждому мастеру, где общая выручка мастера превысила 3000 рублей.
SELECT 
masters.fio_master AS Мастер, 
COUNT(visits_records.id_visits_records) AS Количество_выполненных_услуг, 
SUM(visits_records.discount_price) AS Общая_выручка_от_мастера, 
SUM(cashbox_receipts.master_bonus) AS Всего_выплачено_бонусов_мастеру
FROM 
    masters 
INNER JOIN 
visits_records ON masters.id_master = visits_records.id_master
INNER JOIN 
cashbox_receipts ON visits_records.id_visits_records = cashbox_receipts.id_visits_records
GROUP BY 
masters.id_master, 
masters.fio_master
HAVING 
SUM(visits_records.discount_price) > 2000.00 
ORDERBY
Общая_выручка_от_мастера DESC;
Часть 2
1. Вложенный запрос
SELECTfio_clientASКлиент, phone_clientAS Телефон
FROM clients
WHERE id_client IN (
    SELECT id_client
    FROM visits_records
    WHERE id_service IN (
        SELECT id_service
        FROM services 
        WHERE base_price> 3000
)
);

SELECT id_receipt AS Номер_чека, net_profit AS Чистая_прибыль
FROM cashbox_receipts
WHERE net_profit>= ALL (
    SELECT net_profit
    FROM cashbox_receipts
);
1 запрос: Найти клиентов, которые записывались на дорогие услуги (базовая цена > 3000 руб.)

2 вложенный запрос: Найти чек с самой максимальной чистой прибылью среди всех чеков

2. Функция управления потоком
Определяем, была ли предоставлена скидка на услугу при визите
SELECT 
v.id_visits_records AS ID_визита,
s.name_service AS Услуга,
s.base_price AS Цена_по_прайсу,
v.discount_price AS Итоговая_цена,
IF(v.discount_price<s.base_price, 'Соскидкой', 'Безскидки') AS Статус_оплаты
FROM visits_records v
JOIN services s ON v.id_service = s.id_service;
3. Представления
 Постоянное представление для кассового отчета директора
CREATE VIEW v_cashbox_report AS
SELECT 
r.id_receipt AS Номер_чека,
v.visit_date AS Дата_визита,
c.fio_client AS Клиент,
m.fio_master AS Мастер,
s.name_service AS Услуга,
r.payment_type AS Способ_оплаты,
v.discount_price AS Выручка,
r.net_profit AS Чистая_прибыль
FROM cashbox_receipts r
JOIN visits_records v ON r.id_visits_records = v.id_visits_records
JOIN clients c ON v.id_client = c.id_client
JOIN masters m ON v.id_master = m.id_master
JOIN services s ON v.id_service = s.id_service;

 Проверка представления
SELECT * FROM v_cashbox_report;

 Временное представление (CTE) через WITH: количество визитов и выручка мастеров
WITH MasterSummary AS (
    SELECT 
id_master, 
COUNT(id_visits_records) AS total_visits,
SUM(discount_price) AS total_sum
    FROM visits_records
    GROUP BY id_master
)
SELECT 
m.fio_master AS Мастер, 
ms.total_visits AS Количество_визитов, 
ms.total_sum AS Общая_выручка
FROM masters m
JOIN MasterSummary ms ON m.id_master = ms.id_master;
4. Анализ и оптимизация запросов
 Проверяем план выполнения запроса до создания индекса
EXPLAIN SELECT * FROM visits_records
WHERE visit_date = '2026-10-25' AND visit_time = '14:00:00';

 Создаем индекс для ускорения поиска по дате и времени визита
CREATE INDEX idx_visit_datetime ON visits_records(visit_date, visit_time);

 Проверяем план выполнения после создания индекса
EXPLAIN SELECT * FROM visits_records
WHERE visit_date = '2026-10-25' AND visit_time = '14:00:00';
5. Механизм транзакций 
Для определения максимального ключа, который уже есть
SELECT
(SELECT MAX(id_visits_records) FROM visits_records) AS max_visit_id,
    (SELECT MAX(id_receipt) FROM cashbox_receipts) AS max_receipt_id;
START TRANSACTION;

INSERT INTO visits_records (id_visits_records, id_client, id_master, id_service, visit_date, visit_time, discount_price)
VALUES (1006, 'C0001', 'M001', 'S-01', '2026-11-15', '12:00:00', 1500.00);

INSERT INTO cashbox_receipts (id_receipt, id_visits_records, payment_type, master_bonus, net_profit)
VALUES ('RC-00006', 1006, 'СБП', 600.00, 700.00);

COMMIT;
6. Подготовленные запросы
 Подготовка запроса для вывода расписания конкретного мастера на дату
PREPARE show_schedule FROM 
'SELECT v.visit_time AS Время, c.fio_client AS Клиент, s.name_service AS Услуга
 FROM visits_records v
 JOIN clients c ON v.id_client = c.id_client
 JOIN services s ON v.id_service = s.id_service
 WHERE v.id_master= ? AND v.visit_date= ?';

SET @master_id = 'M002';
SET @v_date = '2026-10-25';

 Выполнениезапроса
EXECUTE show_schedule USING @master_id, @v_date;

 Удаление подготовленного запроса
DEALLOCATE PREPARE show_schedule;
Часть 3. Процедурные расширения sql
1. Хранимые процедуры (PROCEDURE)
 Новая таблица для хранения сводной статистики по прибыли
CREATE TABLE profit_report (
id_report INT AUTO_INCREMENT PRIMARY KEY,
report_date DATE NOT NULL,
avg_profitDECIMAL(10,2),
sum_profitDECIMAL(10,2),
max_profitDECIMAL(10,2),
min_profitDECIMAL(10,2)
);

DELIMITER //

 Процедура 1: расчет описательной статистики по прибыли и вставка строки с текущей датой
CREATE PROCEDURE calc_profit_statistics()
BEGIN
    INSERT INTO profit_report (report_date, avg_profit, sum_profit, max_profit, min_profit)
    SELECT 
CURDATE(), 
AVG(net_profit), 
SUM(net_profit), 
MAX(net_profit), 
MIN(net_profit)
    FROM cashbox_receipts;
END //
В поле разделитель указать как разделитель //
 Процедура 2: обновление процента мастера по его ID
CREATE PROCEDURE change_master_percent(IN p_id_master VARCHAR(50), IN p_new_percent INT)
BEGIN
    UPDATE masters 
    SET percent_master = p_new_percent
    WHERE id_master = p_id_master;
END //

DELIMITER ;
В поле разделитель указать как разделитель //

 Проверка работы процедур:
CALL calc_profit_statistics();
SELECT * FROM profit_report;

CALL change_master_percent('M001', 45);
SELECT * FROM masters;
2. Хранимые функции (FUNCTION)
DELIMITER //

 Функция 1: подсчет количества чеков по выбранному способу оплаты через локальную переменную
CREATE FUNCTION count_receipts_by_type(p_type VARCHAR(50))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total_count INT DEFAULT 0;

    SELECT COUNT(*) INTO total_count 
    FROM cashbox_receipts 
    WHERE payment_type = p_type;

RETURN total_count;
END //

 Функция 2: расчет суммы бонуса мастера от стоимости услуги
CREATE FUNCTION calc_bonus(p_price DECIMAL(10,2), p_percent INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE bonus_sum DECIMAL(10,2);
    SET bonus_sum = p_price * p_percent / 100;
    RETURN bonus_sum;
END //

DELIMITER ;

 Проверкаработыфункций:
SELECT count_receipts_by_type('Карта') AS Чеков_по_карте;
SELECT calc_bonus(3000.00, 40) AS Бонус_мастера;
3. Триггеры
 Добавляем поле для счетчика визитов у мастера и заполняем текущими значениями
ALTER TABLE masters ADD COLUMN visits_count INT DEFAULT 0;

UPDATE masters m 
SET visits_count = (
    SELECT COUNT(*) FROM visits_records v WHERE v.id_master = m.id_master
);

DELIMITER //

 Триггер 1: при добавлении нового визита увеличиваем счетчик у мастера на 1
CREATE TRIGGER trg_after_visit_insert
AFTER INSERT ON visits_records
FOR EACH ROW
BEGIN
    UPDATE masters 
    SET visits_count = visits_count + 1 
    WHERE id_master = NEW.id_master;
END //

 Триггер 2: при удалении визита уменьшаем счетчик у мастера на 1
CREATE TRIGGER trg_after_visit_delete
AFTER DELETE ON visits_records
FOR EACH ROW
BEGIN
    UPDATE masters 
    SET visits_count = visits_count - 1 
    WHERE id_master = OLD.id_master;
END //

 Триггер 3: проверка перед вставкой чека (чтобы бонус мастера не был отрицательным)
CREATE TRIGGER trg_before_receipt_insert
BEFORE INSERT ON cashbox_receipts
FOR EACH ROW
BEGIN
    IF NEW.master_bonus< 0 THEN
        SET NEW.master_bonus = 0;
    END IF;
END //

DELIMITER ;

 Проверка работы триггеров:
INSERT INTO visits_records (id_visits_records, id_client, id_master, id_service, visit_date, visit_time, discount_price)
VALUES (1007, 'C0001', 'M001', 'S-01', '2026-11-20', '15:00:00', 1500.00);

SELECT id_master, fio_master, visits_count FROM masters WHERE id_master = 'M001';

DELETE FROM visits_records WHERE id_visits_records = 1007;

SELECT id_master, fio_master, visits_count FROM masters WHERE id_master = 'M001';
4. Курсоры 
 Таблица для резервной копии чеков
CREATE TABLE cashbox_receipts_backup (
    id_receipt VARCHAR(50),
    id_visits_records BIGINT,
    payment_type VARCHAR(50),
    master_bonus DECIMAL(10,2),
    net_profit DECIMAL(10,2),
    backup_date DATETIME
);
 Курсор 1: резервноекопированиетаблицыcashbox_receipts
CREATE PROCEDURE backup_receipts_cursor()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_id_rec VARCHAR(50);
    DECLARE v_id_vis BIGINT;
    DECLARE v_pay VARCHAR(50);
    DECLARE v_bonus DECIMAL(10,2);
    DECLARE v_profit DECIMAL(10,2);

    DECLARE cur_backup CURSOR FOR 
        SELECT id_receipt, id_visits_records, payment_type, master_bonus, net_profit
        FROM cashbox_receipts;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur_backup;

    read_loop: LOOP
        FETCH cur_backup INTO v_id_rec, v_id_vis, v_pay, v_bonus, v_profit;
        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO cashbox_receipts_backup
        VALUES (v_id_rec, v_id_vis, v_pay, v_bonus, v_profit, NOW());
    END LOOP;

    CLOSE cur_backup;
END //
 Курсор 2: подсчет суммы чистой прибыли по оплатам через СБП и Карту
CREATE PROCEDURE calc_cashless_profit(OUT total_cashless DECIMAL(10,2))
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_pay VARCHAR(50);
    DECLARE v_profit DECIMAL(10,2);

    DECLARE cur_profit CURSOR FOR 
        SELECT payment_type, net_profit FROM cashbox_receipts;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    SET total_cashless = 0;
    OPEN cur_profit;

    calc_loop: LOOP
        FETCH cur_profit INTO v_pay, v_profit;
        IF done = 1 THEN
            LEAVE calc_loop;
        END IF;

        IF v_pay IN ('Карта', 'СБП') THEN
            SET total_cashless = total_cashless + v_profit;
        END IF;
    END LOOP;

    CLOSE cur_profit;
END //
 Проверка курсоров:
CALL backup_receipts_cursor();
SELECT * FROM cashbox_receipts_backup;

CALL calc_cashless_profit(@res);
SELECT @res AS Прибыль_по_безналу;
Часть 4
 Поиск пропусков
SELECT 
    visit_id,
    client_name,
    COALESCE(NULLIF(TRIM(master_name), ''), 'Мастер не указан') AS мастер,
    COALESCE(NULLIF(TRIM(price_raw), ''), 'Нет цены') AS цена,
    ISNULL(NULLIF(TRIM(price_raw), '')) AS пропуск_цены
FROM raw_visits
WHERE TRIM(master_name) = '' OR master_name IS NULL
   OR TRIM(price_raw) = '' OR price_raw IS NULL;

 Поиск дубликатов
SELECT visit_id, visit_date, client_name, COUNT(*) AS количество
FROM raw_visits
GROUP BY visit_id, visit_date, client_name
HAVING COUNT(*) > 1;
Унификация и преобразование типов
CREATE TABLE clean_visits AS
SELECT 
    CONVERT(TRIM(visit_id), UNSIGNED) AS visit_id,
    STR_TO_DATE(TRIM(visit_date), '%Y-%m-%d') AS visit_date,
    TRIM(client_name) AS client_name,
    COALESCE(NULLIF(TRIM(master_name), ''), 'Не назначен') AS master_name,
    TRIM(service_name) AS service_name,
    CASE 
        WHEN LOWER(TRIM(payment_type)) = 'карта' THEN 'Карта'
        WHEN LOWER(TRIM(payment_type)) = 'сбп' THEN 'СБП'
        ELSE 'Наличные'
    END AS payment_type,
    CONVERT(REPLACE(TRIM(price_raw), ',', '.'), DECIMAL(10,2)) AS price
FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY visit_id ORDER BY visit_id) AS rn
    FROM raw_visits
) t
WHERE rn = 1 AND TRIM(price_raw) != '';
Проверка на наличие выбросов
SELECT *
FROM clean_visits
WHERE price > (SELECT AVG(price) + 2 * STDDEV(price) FROM clean_visits)
   OR price < (SELECT AVG(price) - 2 * STDDEV(price) FROM clean_visits);
Вычисление описательных статистик
 Среднее, стандартное отклонение, минимум, максимум
SELECT 
    ROUND(AVG(price), 2) AS среднее,
    ROUND(STDDEV(price), 2) AS станд_отклонение,
    MIN(price) AS минимум,
    MAX(price) AS максимум
FROM clean_visits;

 Мода (самая частая цена)
SELECT price AS мода, COUNT(*) AS частота
FROM clean_visits
GROUP BY price
ORDER BY частота DESC
LIMIT 1;

 Медиана
WITH sorted AS (
    SELECT 
        price,
        ROW_NUMBER() OVER (ORDER BY price) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM clean_visits
)
SELECT ROUND(AVG(price), 2) AS медиана
FROM sorted
WHERE row_num IN (FLOOR((total_rows + 1) / 2), CEIL((total_rows + 1) / 2));

 Квартили
SELECT 
    quartile AS номер_квартиля,
    MIN(price) AS мин_в_квартиле,
    MAX(price) AS макс_в_квартиле
FROM (
    SELECT price, NTILE(4) OVER (ORDER BY price) AS quartile
    FROM clean_visits
) q
GROUP BY quartile;
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS скользящее_среднее_3
FROM clean_visits;
Оконные функции
CREATE VIEW visits_analytics AS
SELECT 
    v.id_visits_records AS ID_визита, 
    v.visit_date AS Дата, 
    m.fio_master AS Мастер, 
    v.discount_price AS Цена_визита, 
    DENSE_RANK() OVER (ORDER BY v.discount_price DESC) AS ранг_по_цене, 
    NTILE(2) OVER (ORDER BY v.discount_price) AS ценовая_группа, 
    COALESCE(LAG(v.discount_price, 1) OVER (ORDER BY v.visit_date, v.visit_time), 0) AS цена_прошлого_визита, 
    ROUND(AVG(v.discount_price) OVER (ORDER BY v.visit_date, v.visit_time ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS скользящее_среднее 
FROM visits_records v 
JOIN masters m ON v.id_master = m.id_master;
