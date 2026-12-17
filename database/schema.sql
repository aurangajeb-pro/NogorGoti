-- NogorGoti schema extracted from the original database design.
-- Import into an empty database before loading demo.sql.

CREATE TABLE `companies` (
  `company_id` int(11) NOT NULL,
  `company_name` varchar(100) NOT NULL,
  `contact_number` varchar(20) NOT NULL,
  `address` varchar(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `fares` (
  `fare_id` int(11) NOT NULL,
  `transport_type` varchar(20) NOT NULL DEFAULT 'BUS',
  `standard_fare` decimal(6,2) NOT NULL,
  `student_fare` decimal(6,2) DEFAULT NULL,
  `origin_stop_id` int(11) NOT NULL,
  `destination_stop_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `fare_logs` (
  `fare_log_id` int(11) NOT NULL,
  `amount_paid` decimal(6,2) NOT NULL,
  `transport_type` varchar(20) NOT NULL DEFAULT 'BUS',
  `origin_stop_id` int(11) NOT NULL,
  `destination_stop_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `feedback` (
  `feedback_id` int(11) NOT NULL,
  `comment` text NOT NULL,
  `feedback_type` enum('RATING','COMPLAINT') NOT NULL,
  `rating_value` tinyint(4) DEFAULT NULL,
  `complaint_category` varchar(50) DEFAULT NULL,
  `status` enum('SUBMITTED','IN_PROGRESS','VERIFIED') DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `user_id` int(11) NOT NULL,
  `transport_id` int(11) DEFAULT NULL,
  `company_id` int(11) DEFAULT NULL,
  `route_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `forum_posts` (
  `post_id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `forum_replies` (
  `reply_id` int(11) NOT NULL,
  `reply_text` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `post_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `routes` (
  `route_id` int(11) NOT NULL,
  `route_name` varchar(150) NOT NULL,
  `route_number` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `route_stops` (
  `route_id` int(11) NOT NULL,
  `stop_id` int(11) NOT NULL,
  `stop_sequence` int(11) NOT NULL,
  `distance_from_previous` decimal(6,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `served_by` (
  `route_id` int(11) NOT NULL,
  `transport_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `stops` (
  `stop_id` int(11) NOT NULL,
  `stop_name` varchar(100) NOT NULL,
  `location` varchar(200) NOT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `student_verifications` (
  `verification_id` int(11) NOT NULL,
  `student_id_number` varchar(50) NOT NULL,
  `institution_name` varchar(150) NOT NULL,
  `id_card_url` varchar(255) DEFAULT NULL,
  `verification_status` enum('PENDING','VERIFIED','REJECTED') NOT NULL DEFAULT 'PENDING',
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `transport` (
  `transport_id` int(11) NOT NULL,
  `transport_type` varchar(20) NOT NULL DEFAULT 'BUS',
  `transport_number` varchar(30) NOT NULL,
  `capacity` int(11) NOT NULL,
  `company_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('PASSENGER','ADMIN') NOT NULL DEFAULT 'PASSENGER',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `companies`
  ADD PRIMARY KEY (`company_id`),
  ADD UNIQUE KEY `company_name` (`company_name`);

ALTER TABLE `fares`
  ADD PRIMARY KEY (`fare_id`),
  ADD UNIQUE KEY `uq_fare_pair` (`transport_type`,`origin_stop_id`,`destination_stop_id`),
  ADD KEY `fk_fare_origin` (`origin_stop_id`),
  ADD KEY `fk_fare_dest` (`destination_stop_id`);

ALTER TABLE `fare_logs`
  ADD PRIMARY KEY (`fare_log_id`),
  ADD KEY `fk_fl_origin` (`origin_stop_id`),
  ADD KEY `fk_fl_dest` (`destination_stop_id`),
  ADD KEY `fk_fl_user` (`user_id`);

ALTER TABLE `feedback`
  ADD PRIMARY KEY (`feedback_id`),
  ADD KEY `fk_fb_user` (`user_id`),
  ADD KEY `fk_fb_transport` (`transport_id`),
  ADD KEY `fk_fb_company` (`company_id`),
  ADD KEY `fk_fb_route` (`route_id`);

ALTER TABLE `forum_posts`
  ADD PRIMARY KEY (`post_id`),
  ADD KEY `fk_fp_user` (`user_id`);

ALTER TABLE `forum_replies`
  ADD PRIMARY KEY (`reply_id`),
  ADD KEY `fk_fr_post` (`post_id`),
  ADD KEY `fk_fr_user` (`user_id`);

ALTER TABLE `routes`
  ADD PRIMARY KEY (`route_id`),
  ADD UNIQUE KEY `route_number` (`route_number`);

ALTER TABLE `route_stops`
  ADD PRIMARY KEY (`route_id`,`stop_sequence`),
  ADD KEY `fk_rs_stop` (`stop_id`);

ALTER TABLE `served_by`
  ADD PRIMARY KEY (`route_id`,`transport_id`),
  ADD KEY `fk_sb_transport` (`transport_id`);

ALTER TABLE `stops`
  ADD PRIMARY KEY (`stop_id`);

ALTER TABLE `student_verifications`
  ADD PRIMARY KEY (`verification_id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

ALTER TABLE `transport`
  ADD PRIMARY KEY (`transport_id`),
  ADD UNIQUE KEY `transport_number` (`transport_number`),
  ADD KEY `fk_transport_company` (`company_id`);

ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `phone` (`phone`);

ALTER TABLE `companies`
  MODIFY `company_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `fares`
  MODIFY `fare_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `fare_logs`
  MODIFY `fare_log_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `feedback`
  MODIFY `feedback_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `forum_posts`
  MODIFY `post_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `forum_replies`
  MODIFY `reply_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `routes`
  MODIFY `route_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `stops`
  MODIFY `stop_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `student_verifications`
  MODIFY `verification_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `transport`
  MODIFY `transport_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `fares`
  ADD CONSTRAINT `fk_fare_dest` FOREIGN KEY (`destination_stop_id`) REFERENCES `stops` (`stop_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fare_origin` FOREIGN KEY (`origin_stop_id`) REFERENCES `stops` (`stop_id`) ON DELETE CASCADE;

ALTER TABLE `fare_logs`
  ADD CONSTRAINT `fk_fl_dest` FOREIGN KEY (`destination_stop_id`) REFERENCES `stops` (`stop_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fl_origin` FOREIGN KEY (`origin_stop_id`) REFERENCES `stops` (`stop_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fl_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `feedback`
  ADD CONSTRAINT `fk_fb_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fb_route` FOREIGN KEY (`route_id`) REFERENCES `routes` (`route_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fb_transport` FOREIGN KEY (`transport_id`) REFERENCES `transport` (`transport_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fb_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `forum_posts`
  ADD CONSTRAINT `fk_fp_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `forum_replies`
  ADD CONSTRAINT `fk_fr_post` FOREIGN KEY (`post_id`) REFERENCES `forum_posts` (`post_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_fr_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `route_stops`
  ADD CONSTRAINT `fk_rs_route` FOREIGN KEY (`route_id`) REFERENCES `routes` (`route_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_rs_stop` FOREIGN KEY (`stop_id`) REFERENCES `stops` (`stop_id`) ON DELETE CASCADE;

ALTER TABLE `served_by`
  ADD CONSTRAINT `fk_sb_route` FOREIGN KEY (`route_id`) REFERENCES `routes` (`route_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sb_transport` FOREIGN KEY (`transport_id`) REFERENCES `transport` (`transport_id`) ON DELETE CASCADE;

ALTER TABLE `student_verifications`
  ADD CONSTRAINT `fk_verif_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

ALTER TABLE `transport`
  ADD CONSTRAINT `fk_transport_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`company_id`) ON DELETE CASCADE;
