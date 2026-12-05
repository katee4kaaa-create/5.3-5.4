-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Дек 05 2026 г., 08:40
-- Версия сервера: 10.4.28-MariaDB
-- Версия PHP: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `base_l`
--

DELIMITER $$
--
-- Процедуры
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `backup_receipts_cursor` ()   BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `calc_cashless_profit` (OUT `total_cashless` DECIMAL(10,2))   BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `calc_profit_statistics` ()   BEGIN
    INSERT INTO profit_report (report_date, avg_profit, sum_profit, max_profit, min_profit)
    SELECT 
CURDATE(), 
AVG(net_profit), 
SUM(net_profit), 
MAX(net_profit), 
MIN(net_profit)
    FROM cashbox_receipts;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `change_master_percent` (IN `p_id_master` VARCHAR(50), IN `p_new_percent` INT)   BEGIN
    UPDATE masters 
    SET percent_master = p_new_percent
    WHERE id_master = p_id_master;
END$$

--
-- Функции
--
CREATE DEFINER=`root`@`localhost` FUNCTION `calc_bonus` (`p_price` DECIMAL(10,2), `p_percent` INT) RETURNS DECIMAL(10,2) DETERMINISTIC BEGIN
    DECLARE bonus_sum DECIMAL(10,2);
    SET bonus_sum = p_price * p_percent / 100;
    RETURN bonus_sum;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `count_receipts_by_type` (`p_type` VARCHAR(50)) RETURNS INT(11) DETERMINISTIC BEGIN
    DECLARE total_count INT DEFAULT 0;

    SELECT COUNT(*) INTO total_count 
    FROM cashbox_receipts 
    WHERE payment_type = p_type;

RETURN total_count;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `bd_2`
--

CREATE TABLE `bd_2` (
  `visit_id` int(4) DEFAULT NULL,
  `visit_date` varchar(10) DEFAULT NULL,
  `client_name` varchar(13) DEFAULT NULL,
  `master_name` varchar(14) DEFAULT NULL,
  `service_name` varchar(15) DEFAULT NULL,
  `payment_type` varchar(9) DEFAULT NULL,
  `price_raw` varchar(5) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

--
-- Дамп данных таблицы `bd_2`
--

INSERT INTO `bd_2` (`visit_id`, `visit_date`, `client_name`, `master_name`, `service_name`, `payment_type`, `price_raw`) VALUES
(1001, '01.11.2026', 'Смирнова Е.В', 'Петрова Анна ', 'Окрашивание', 'карта', '4500'),
(1002, '02.11.2026', 'Кузнецов О.Н', 'Иванов Игорь', 'Мужская стрижка', 'наличные', '1500'),
(1003, '03.11.2026', 'Попова М.А', 'Сидорова Елена', 'Маникюр', 'наличные', '1500'),
(1004, '04.11.2026', 'Волков Д.С', '', 'Мужская стрижка', 'СБП', '2000'),
(1005, '05.11.2026', 'Морозова А.И', 'Петрова Анна ', 'Окрашивание', 'карта', '1500'),
(1006, '06.11.2026', 'Новиков П.Р', 'Иванов Игорь', 'Мужская стрижка', 'карта', '5000'),
(1007, '07.11.2026', 'Соколова К.В', 'Сидорова Елена', 'Маникюр', 'наличные ', ''),
(1008, '08.11.2026', 'Лебедев А.А', 'Иванов Игорь', 'Мужская стрижка', 'СБП', '2200'),
(1009, '09.11.2026', 'Козлова Т.Н', 'Петрова Анна ', 'Окрашивание', 'карта ', '1500'),
(1010, '10.11.2026', 'Егоров М.В', '', 'Мужская стрижка', 'СБП', '4800'),
(1011, '11.11.2026', 'Николаева О.С', 'Сидорова Елена', 'Маникюр', 'наличные ', '2000'),
(1012, '12.11.2026', 'Орлов И.П', 'Иванов Игорь', 'Мужская стрижка', 'карта', '2100'),
(1013, '13.11.2026', 'Андреева В.К', 'Петрова Анна ', 'Окрашивание', 'СБП', '1500'),
(1014, '14.11.2026', 'Макаров С.Д', 'Иванов Игорь', 'Мужская стрижка', 'карта ', '5200'),
(1015, '15.11.2026', 'Захарова Н.Г', 'Сидорова Елена', 'Маникюр', 'наличные', '1600'),
(1015, '15.11.2026', 'Захарова Н.Г', 'Сидорова Елена', 'Маникюр', 'СБП', '2000'),
(1016, '17.11.2026', 'Зайцев Р.М', 'Иванов Игорь', 'Мужская стрижка', 'сбп', '2000'),
(1017, '18.11.2026', 'Соловьева Е.А', 'Петрова Анна ', 'Окрашивание', 'карта', '1500'),
(1018, '19.11.2026', 'Борисов К.Л', 'Петрова Анна ', 'Мужская стрижка', 'наличные', '4900'),
(1019, '20.11.2026', 'Яковлева Д.М', 'Сидорова Елена', 'Маникюр', 'карта', '55000'),
(1020, '21.11.2026', 'Григорьев В.П', 'Иванов Игорь', 'Мужская стрижка', 'СБП', '2000');

-- --------------------------------------------------------

--
-- Структура таблицы `cashbox_receipts`
--

CREATE TABLE `cashbox_receipts` (
  `id_receipt` varchar(50) NOT NULL,
  `id_visits_records` bigint(20) NOT NULL,
  `payment_type` varchar(50) NOT NULL CHECK (`payment_type` in ('Карта','Наличные','СБП')),
  `master_bonus` decimal(10,2) NOT NULL CHECK (`master_bonus` >= 0),
  `net_profit` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `cashbox_receipts`
--

INSERT INTO `cashbox_receipts` (`id_receipt`, `id_visits_records`, `payment_type`, `master_bonus`, `net_profit`) VALUES
('RC-00001', 1001, 'Карта', 2250.00, 1500.00),
('RC-00002', 1002, 'Наличные', 600.00, 700.00),
('RC-00003', 1003, 'СБП', 1125.00, 1075.00),
('RC-00004', 1004, 'Карта', 315.00, 485.00),
('RC-00005', 1005, 'Наличные', 1215.00, 1185.00);

--
-- Триггеры `cashbox_receipts`
--
DELIMITER $$
CREATE TRIGGER `trg_before_receipt_insert` BEFORE INSERT ON `cashbox_receipts` FOR EACH ROW BEGIN
    IF NEW.master_bonus< 0 THEN
        SET NEW.master_bonus = 0;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `cashbox_receipts_backup`
--

CREATE TABLE `cashbox_receipts_backup` (
  `id_receipt` varchar(50) DEFAULT NULL,
  `id_visits_records` bigint(20) DEFAULT NULL,
  `payment_type` varchar(50) DEFAULT NULL,
  `master_bonus` decimal(10,2) DEFAULT NULL,
  `net_profit` decimal(10,2) DEFAULT NULL,
  `backup_date` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `cashbox_receipts_backup`
--

INSERT INTO `cashbox_receipts_backup` (`id_receipt`, `id_visits_records`, `payment_type`, `master_bonus`, `net_profit`, `backup_date`) VALUES
('RC-00001', 1001, 'Карта', 2250.00, 1500.00, '2026-12-04 23:00:49'),
('RC-00002', 1002, 'Наличные', 600.00, 700.00, '2026-12-04 23:00:49'),
('RC-00003', 1003, 'СБП', 1125.00, 1075.00, '2026-12-04 23:00:49'),
('RC-00004', 1004, 'Карта', 315.00, 485.00, '2026-12-04 23:00:49'),
('RC-00005', 1005, 'Наличные', 1215.00, 1185.00, '2026-12-04 23:00:49'),
('RC-00001', 1001, 'Карта', 2250.00, 1500.00, '2026-12-05 11:33:42'),
('RC-00002', 1002, 'Наличные', 600.00, 700.00, '2026-12-05 11:33:42'),
('RC-00003', 1003, 'СБП', 1125.00, 1075.00, '2026-12-05 11:33:42'),
('RC-00004', 1004, 'Карта', 315.00, 485.00, '2026-12-05 11:33:42'),
('RC-00005', 1005, 'Наличные', 1215.00, 1185.00, '2026-12-05 11:33:42');

-- --------------------------------------------------------

--
-- Структура таблицы `clean_visits`
--

CREATE TABLE `clean_visits` (
  `visit_id` bigint(20) UNSIGNED DEFAULT NULL,
  `visit_date` date DEFAULT NULL,
  `client_name` varchar(100) DEFAULT NULL,
  `master_name` varchar(100) DEFAULT NULL,
  `service_name` varchar(100) DEFAULT NULL,
  `payment_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Структура таблицы `clients`
--

CREATE TABLE `clients` (
  `id_client` varchar(50) NOT NULL,
  `fio_client` varchar(255) NOT NULL,
  `phone_client` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `clients`
--

INSERT INTO `clients` (`id_client`, `fio_client`, `phone_client`) VALUES
('C0001', 'Смирнова Елена Васильевна', '+7 (911) 000-11-22'),
('C0002', 'Кузнецов Олег Николаевич', '+7 (922) 777-88-99'),
('C0003', 'Волкова Мария Александровна', '+7 (912) 888-99-00'),
('C0004', 'Соколов Артем Игоревич', '+7 (913) 111-00-22'),
('C0005', 'Морозова Дарья Сергеевна', '+7 (914) 222-33-44');

-- --------------------------------------------------------

--
-- Структура таблицы `masters`
--

CREATE TABLE `masters` (
  `id_master` varchar(50) NOT NULL,
  `fio_master` varchar(255) NOT NULL,
  `phone_master` varchar(50) NOT NULL,
  `percent_master` int(11) NOT NULL CHECK (`percent_master` between 0 and 100),
  `visits_count` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `masters`
--

INSERT INTO `masters` (`id_master`, `fio_master`, `phone_master`, `percent_master`, `visits_count`) VALUES
('M001', 'Иванов Игорь Петрович', '+7 (999) 111-22-33', 45, 1),
('M002', 'Петрова Анна Сергеевна', '+7 (999) 222-33-44', 50, 1),
('M003', 'Сидорова Елена Викторовна', '+7 (999) 333-44-55', 45, 2),
('M004', 'Козлов Дмитрий Андреевич', '+7 (999) 444-55-66', 35, 1);

-- --------------------------------------------------------

--
-- Структура таблицы `profit_report`
--

CREATE TABLE `profit_report` (
  `id_report` int(11) NOT NULL,
  `report_date` date NOT NULL,
  `avg_profit` decimal(10,2) DEFAULT NULL,
  `sum_profit` decimal(10,2) DEFAULT NULL,
  `max_profit` decimal(10,2) DEFAULT NULL,
  `min_profit` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `profit_report`
--

INSERT INTO `profit_report` (`id_report`, `report_date`, `avg_profit`, `sum_profit`, `max_profit`, `min_profit`) VALUES
(1, '2026-12-04', 989.00, 4945.00, 1500.00, 485.00),
(2, '2026-12-05', 989.00, 4945.00, 1500.00, 485.00);

-- --------------------------------------------------------

--
-- Структура таблицы `raw_visits`
--

CREATE TABLE `raw_visits` (
  `visit_id` varchar(20) DEFAULT NULL,
  `visit_date` varchar(30) DEFAULT NULL,
  `client_name` varchar(100) DEFAULT NULL,
  `master_name` varchar(100) DEFAULT NULL,
  `service_name` varchar(100) DEFAULT NULL,
  `payment_type` varchar(50) DEFAULT NULL,
  `price_raw` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Структура таблицы `services`
--

CREATE TABLE `services` (
  `id_service` varchar(50) NOT NULL,
  `name_service` varchar(255) NOT NULL,
  `duration_service` int(11) NOT NULL CHECK (`duration_service` > 0),
  `base_price` decimal(10,2) NOT NULL CHECK (`base_price` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `services`
--

INSERT INTO `services` (`id_service`, `name_service`, `duration_service`, `base_price`) VALUES
('S-01', 'Мужская стрижка', 30, 1500.00),
('S-02', 'Окрашивание волос', 120, 5000.00),
('S-03', 'Маникюр с покрытием гель-лак', 90, 2500.00),
('S-04', 'Укладка вечерняя', 60, 3000.00),
('S-05', 'Стрижка бороды и усов', 30, 1000.00);

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `visits_analytics`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `visits_analytics` (
`ID_визита` bigint(20)
,`Дата` date
,`Мастер` varchar(255)
,`Цена_визита` decimal(10,2)
,`ранг_по_цене` bigint(21)
,`ценовая_группа` bigint(21)
,`цена_прошлого_визита` decimal(10,2)
,`скользящее_среднее` decimal(11,2)
);

-- --------------------------------------------------------

--
-- Структура таблицы `visits_records`
--

CREATE TABLE `visits_records` (
  `id_visits_records` bigint(20) NOT NULL,
  `id_client` varchar(50) NOT NULL,
  `id_master` varchar(50) NOT NULL,
  `id_service` varchar(50) NOT NULL,
  `visit_date` date NOT NULL,
  `visit_time` time NOT NULL,
  `discount_price` decimal(10,2) NOT NULL CHECK (`discount_price` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп данных таблицы `visits_records`
--

INSERT INTO `visits_records` (`id_visits_records`, `id_client`, `id_master`, `id_service`, `visit_date`, `visit_time`, `discount_price`) VALUES
(1001, 'C0001', 'M002', 'S-02', '2026-10-25', '14:00:00', 4500.00),
(1002, 'C0002', 'M001', 'S-01', '2026-10-25', '10:30:00', 1500.00),
(1003, 'C0003', 'M003', 'S-03', '2026-10-26', '11:00:00', 2500.00),
(1004, 'C0004', 'M004', 'S-05', '2026-10-26', '13:30:00', 900.00),
(1005, 'C0005', 'M003', 'S-04', '2026-10-27', '16:00:00', 2700.00);

--
-- Триггеры `visits_records`
--
DELIMITER $$
CREATE TRIGGER `trg_after_visit_delete` AFTER DELETE ON `visits_records` FOR EACH ROW BEGIN
    UPDATE masters 
    SET visits_count = visits_count - 1 
    WHERE id_master = OLD.id_master;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_after_visit_insert` AFTER INSERT ON `visits_records` FOR EACH ROW BEGIN
    UPDATE masters 
    SET visits_count = visits_count + 1 
    WHERE id_master = NEW.id_master;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `v_cashbox_report`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `v_cashbox_report` (
`Номер_чека` varchar(50)
,`Дата_визита` date
,`Клиент` varchar(255)
,`Мастер` varchar(255)
,`Услуга` varchar(255)
,`Способ_оплаты` varchar(50)
,`Выручка` decimal(10,2)
,`Чистая_прибыль` decimal(10,2)
);

-- --------------------------------------------------------

--
-- Структура для представления `visits_analytics`
--
DROP TABLE IF EXISTS `visits_analytics`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `visits_analytics`  AS SELECT `v`.`id_visits_records` AS `ID_визита`, `v`.`visit_date` AS `Дата`, `m`.`fio_master` AS `Мастер`, `v`.`discount_price` AS `Цена_визита`, dense_rank() over ( order by `v`.`discount_price` desc) AS `ранг_по_цене`, ntile(2) over ( order by `v`.`discount_price`) AS `ценовая_группа`, coalesce(lag(`v`.`discount_price`,1) over ( order by `v`.`visit_date`,`v`.`visit_time`),0) AS `цена_прошлого_визита`, round(avg(`v`.`discount_price`) over ( order by `v`.`visit_date`,`v`.`visit_time` rows between 2 preceding and  current row ),2) AS `скользящее_среднее` FROM (`visits_records` `v` join `masters` `m` on(`v`.`id_master` = `m`.`id_master`)) ;

-- --------------------------------------------------------

--
-- Структура для представления `v_cashbox_report`
--
DROP TABLE IF EXISTS `v_cashbox_report`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_cashbox_report`  AS SELECT `r`.`id_receipt` AS `Номер_чека`, `v`.`visit_date` AS `Дата_визита`, `c`.`fio_client` AS `Клиент`, `m`.`fio_master` AS `Мастер`, `s`.`name_service` AS `Услуга`, `r`.`payment_type` AS `Способ_оплаты`, `v`.`discount_price` AS `Выручка`, `r`.`net_profit` AS `Чистая_прибыль` FROM ((((`cashbox_receipts` `r` join `visits_records` `v` on(`r`.`id_visits_records` = `v`.`id_visits_records`)) join `clients` `c` on(`v`.`id_client` = `c`.`id_client`)) join `masters` `m` on(`v`.`id_master` = `m`.`id_master`)) join `services` `s` on(`v`.`id_service` = `s`.`id_service`)) ;

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `cashbox_receipts`
--
ALTER TABLE `cashbox_receipts`
  ADD PRIMARY KEY (`id_receipt`),
  ADD UNIQUE KEY `id_visits_records` (`id_visits_records`);

--
-- Индексы таблицы `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id_client`),
  ADD UNIQUE KEY `phone_client` (`phone_client`);

--
-- Индексы таблицы `masters`
--
ALTER TABLE `masters`
  ADD PRIMARY KEY (`id_master`),
  ADD UNIQUE KEY `phone_master` (`phone_master`);

--
-- Индексы таблицы `profit_report`
--
ALTER TABLE `profit_report`
  ADD PRIMARY KEY (`id_report`);

--
-- Индексы таблицы `services`
--
ALTER TABLE `services`
  ADD PRIMARY KEY (`id_service`);

--
-- Индексы таблицы `visits_records`
--
ALTER TABLE `visits_records`
  ADD PRIMARY KEY (`id_visits_records`),
  ADD KEY `fk_visits_client` (`id_client`),
  ADD KEY `fk_visits_master` (`id_master`),
  ADD KEY `fk_visits_service` (`id_service`),
  ADD KEY `idx_visit_date` (`visit_date`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `profit_report`
--
ALTER TABLE `profit_report`
  MODIFY `id_report` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `cashbox_receipts`
--
ALTER TABLE `cashbox_receipts`
  ADD CONSTRAINT `fk_receipt_visit` FOREIGN KEY (`id_visits_records`) REFERENCES `visits_records` (`id_visits_records`);

--
-- Ограничения внешнего ключа таблицы `visits_records`
--
ALTER TABLE `visits_records`
  ADD CONSTRAINT `fk_visits_client` FOREIGN KEY (`id_client`) REFERENCES `clients` (`id_client`),
  ADD CONSTRAINT `fk_visits_master` FOREIGN KEY (`id_master`) REFERENCES `masters` (`id_master`),
  ADD CONSTRAINT `fk_visits_service` FOREIGN KEY (`id_service`) REFERENCES `services` (`id_service`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
