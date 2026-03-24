-- Voluntain schema aligned with current Flutter app state
-- Target: MySQL 5.7+ (Percona compatible)

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- FULL RESET (optional): drop old schema objects before recreate
-- Uncomment this block when you need a clean reinstall.
-- ---------------------------------------------------------------------------
/*
SET FOREIGN_KEY_CHECKS = 0;

DROP TRIGGER IF EXISTS bi_users;
DROP TRIGGER IF EXISTS bi_organizations;
DROP TRIGGER IF EXISTS bi_events;
DROP TRIGGER IF EXISTS bi_applications;
DROP TRIGGER IF EXISTS bu_applications_status;
DROP TRIGGER IF EXISTS bi_participation;
DROP TRIGGER IF EXISTS bi_reviews;
DROP TRIGGER IF EXISTS bu_reviews_rating;
DROP TRIGGER IF EXISTS bi_chat_threads;
DROP TRIGGER IF EXISTS bi_chat_messages;
DROP TRIGGER IF EXISTS ai_chat_messages_touch_thread;
DROP TRIGGER IF EXISTS bi_notifications;
DROP TRIGGER IF EXISTS bi_audit_logs;
DROP TRIGGER IF EXISTS bi_directory_skills;
DROP TRIGGER IF EXISTS bi_directory_event_categories;

DROP PROCEDURE IF EXISTS add_column_if_missing;
DROP PROCEDURE IF EXISTS add_index_if_missing;
DROP FUNCTION IF EXISTS uuid_to_bin_swapped;

DROP TABLE IF EXISTS event_categories;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS chat_threads;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS participation;
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS organization_members;
DROP TABLE IF EXISTS organizations;
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS directory_event_categories;
DROP TABLE IF EXISTS directory_skills;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;
*/

-- ---------------------------------------------------------------------------
-- Core tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS users (
  id BINARY(16) PRIMARY KEY,
  role ENUM('volunteer', 'organizer', 'admin') NOT NULL,
  email VARCHAR(320) NOT NULL UNIQUE,
  phone VARCHAR(32) UNIQUE,
  password_hash TEXT NOT NULL,
  full_name VARCHAR(200) NOT NULL,
  city VARCHAR(120),
  bio TEXT,
  avatar_url VARCHAR(1024),
  help_categories JSON,
  skills JSON,
  rating DECIMAL(3,2) NOT NULL DEFAULT 0.00,
  confirmed_hours INT NOT NULL DEFAULT 0,
  is_blocked BOOLEAN NOT NULL DEFAULT FALSE,
  last_login_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY idx_users_role (role),
  KEY idx_users_full_name (full_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS organizations (
  id BINARY(16) PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  city VARCHAR(120),
  contacts VARCHAR(255),
  website_url VARCHAR(512),
  social_links VARCHAR(512),
  logo_url VARCHAR(1024),
  owner_user_id BINARY(16) NOT NULL,
  status ENUM('pending', 'verified', 'rejected') NOT NULL DEFAULT 'pending',
  verified_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY idx_organizations_status (status),
  KEY idx_organizations_name (name),
  CONSTRAINT fk_org_owner FOREIGN KEY (owner_user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS organization_members (
  organization_id BINARY(16) NOT NULL,
  user_id BINARY(16) NOT NULL,
  member_role ENUM('organizer', 'member') NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (organization_id, user_id),
  CONSTRAINT fk_org_member_org FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE,
  CONSTRAINT fk_org_member_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS events (
  id BINARY(16) PRIMARY KEY,
  organization_id BINARY(16) NOT NULL,
  created_by BINARY(16) NOT NULL,
  title VARCHAR(200) NOT NULL,
  short_description VARCHAR(400),
  full_description TEXT,
  purpose TEXT,
  city VARCHAR(120),
  address VARCHAR(255),
  category VARCHAR(120),
  participation_format VARCHAR(64),
  requirements TEXT,
  skills_needed JSON,
  participant_limit INT NOT NULL DEFAULT 0,
  current_participants INT NOT NULL DEFAULT 0,
  status ENUM('draft', 'published', 'in_progress', 'finished', 'cancelled') NOT NULL DEFAULT 'draft',
  starts_at TIMESTAMP NULL,
  ends_at TIMESTAMP NULL,
  latitude DECIMAL(9,6),
  longitude DECIMAL(9,6),
  organizer_contact VARCHAR(320),
  image_emoji VARCHAR(32),
  image_url VARCHAR(1024),
  volunteer_instructions TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY idx_events_status (status),
  KEY idx_events_org (organization_id),
  KEY idx_events_city (city),
  KEY idx_events_category (category),
  KEY idx_events_start (starts_at),
  CONSTRAINT fk_events_org FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE,
  CONSTRAINT fk_events_creator FOREIGN KEY (created_by) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS applications (
  id BINARY(16) PRIMARY KEY,
  event_id BINARY(16) NOT NULL,
  volunteer_id BINARY(16) NOT NULL,
  volunteer_name VARCHAR(200),
  volunteer_comment TEXT,
  volunteer_skills JSON,
  volunteer_rating_snapshot DECIMAL(3,2),
  volunteer_experience_text VARCHAR(255),
  status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
  decided_by BINARY(16),
  decided_at TIMESTAMP NULL,
  status_updated_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY idx_applications_unique (event_id, volunteer_id),
  KEY idx_applications_event_status (event_id, status),
  KEY idx_applications_volunteer (volunteer_id),
  CONSTRAINT fk_app_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_app_volunteer FOREIGN KEY (volunteer_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_app_decider FOREIGN KEY (decided_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS participation (
  id BINARY(16) PRIMARY KEY,
  event_id BINARY(16) NOT NULL,
  volunteer_id BINARY(16) NOT NULL,
  status ENUM('pending', 'attended', 'absent') NOT NULL DEFAULT 'pending',
  hours_confirmed INT NOT NULL DEFAULT 0,
  confirmed_by BINARY(16),
  confirmed_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY idx_participation_unique (event_id, volunteer_id),
  KEY idx_participation_volunteer (volunteer_id),
  CONSTRAINT fk_part_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_part_volunteer FOREIGN KEY (volunteer_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_part_confirmer FOREIGN KEY (confirmed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS reviews (
  id BINARY(16) PRIMARY KEY,
  event_id BINARY(16),
  author_id BINARY(16) NOT NULL,
  author_name VARCHAR(200),
  target_user_id BINARY(16),
  rating TINYINT UNSIGNED NOT NULL,
  message TEXT,
  is_moderated BOOLEAN NOT NULL DEFAULT FALSE,
  moderated_by BINARY(16),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_reviews_event (event_id),
  KEY idx_reviews_target (target_user_id),
  CONSTRAINT fk_review_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE SET NULL,
  CONSTRAINT fk_review_author FOREIGN KEY (author_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_review_target FOREIGN KEY (target_user_id) REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_review_moderator FOREIGN KEY (moderated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS chat_threads (
  id BINARY(16) PRIMARY KEY,
  event_id BINARY(16) NOT NULL,
  volunteer_id BINARY(16) NOT NULL,
  organizer_id BINARY(16) NOT NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY idx_chat_thread_unique (event_id, volunteer_id, organizer_id),
  KEY idx_chat_threads_event (event_id),
  KEY idx_chat_threads_updated_at (updated_at),
  CONSTRAINT fk_chat_thread_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_chat_thread_volunteer FOREIGN KEY (volunteer_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_chat_thread_organizer FOREIGN KEY (organizer_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS chat_messages (
  id BINARY(16) PRIMARY KEY,
  thread_id BINARY(16) NOT NULL,
  sender_id BINARY(16) NOT NULL,
  sender_name VARCHAR(200),
  message TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_chat_messages_thread_created (thread_id, created_at),
  CONSTRAINT fk_chat_msg_thread FOREIGN KEY (thread_id) REFERENCES chat_threads(id) ON DELETE CASCADE,
  CONSTRAINT fk_chat_msg_sender FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notifications (
  id BINARY(16) PRIMARY KEY,
  user_id BINARY(16) NOT NULL,
  type ENUM('new_application', 'application_status_changed', 'new_message', 'system') NOT NULL,
  title VARCHAR(200),
  body TEXT,
  event_id BINARY(16),
  thread_id BINARY(16),
  payload JSON,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  read_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_notifications_user (user_id),
  KEY idx_notifications_created_at (created_at),
  CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_notifications_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE SET NULL,
  CONSTRAINT fk_notifications_thread FOREIGN KEY (thread_id) REFERENCES chat_threads(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS audit_logs (
  id BINARY(16) PRIMARY KEY,
  actor_id BINARY(16),
  action VARCHAR(128) NOT NULL,
  entity_type VARCHAR(64) NOT NULL,
  entity_id BINARY(16),
  details JSON,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_audit_entity (entity_type, entity_id),
  CONSTRAINT fk_audit_actor FOREIGN KEY (actor_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS directory_skills (
  id BINARY(16) PRIMARY KEY,
  name VARCHAR(200) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS directory_event_categories (
  id BINARY(16) PRIMARY KEY,
  name VARCHAR(200) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS event_categories (
  event_id BINARY(16) NOT NULL,
  category_id BINARY(16) NOT NULL,
  PRIMARY KEY (event_id, category_id),
  CONSTRAINT fk_event_category_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_event_category_category FOREIGN KEY (category_id) REFERENCES directory_event_categories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- UTF-8 conversion for existing tables (safe to run repeatedly)
-- ---------------------------------------------------------------------------

ALTER TABLE users CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE organizations CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE events CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE applications CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE participation CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE reviews CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE chat_threads CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE chat_messages CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE notifications CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE audit_logs CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE directory_skills CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE directory_event_categories CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Migration helpers for existing deployments (idempotent)
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS add_column_if_missing;
DROP PROCEDURE IF EXISTS add_index_if_missing;

DELIMITER $$

CREATE PROCEDURE add_column_if_missing(
  IN p_table_name VARCHAR(64),
  IN p_column_name VARCHAR(64),
  IN p_column_definition TEXT
)
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = p_table_name
  ) AND NOT EXISTS (
    SELECT 1
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = p_table_name
      AND COLUMN_NAME = p_column_name
  ) THEN
    SET @sql = CONCAT(
      'ALTER TABLE `', p_table_name, '` ADD COLUMN ', p_column_definition
    );
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
  END IF;
END$$

CREATE PROCEDURE add_index_if_missing(
  IN p_table_name VARCHAR(64),
  IN p_index_name VARCHAR(64),
  IN p_index_definition TEXT
)
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = p_table_name
  ) AND NOT EXISTS (
    SELECT 1
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = p_table_name
      AND INDEX_NAME = p_index_name
  ) THEN
    SET @sql = CONCAT(
      'ALTER TABLE `', p_table_name, '` ADD ', p_index_definition
    );
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
  END IF;
END$$

DELIMITER ;

CALL add_column_if_missing('users', 'city', 'city VARCHAR(120) NULL');
CALL add_column_if_missing('users', 'bio', 'bio TEXT NULL');
CALL add_column_if_missing('users', 'avatar_url', 'avatar_url VARCHAR(1024) NULL');
CALL add_column_if_missing('users', 'help_categories', 'help_categories JSON NULL');
CALL add_column_if_missing('users', 'last_login_at', 'last_login_at TIMESTAMP NULL');

CALL add_column_if_missing('organizations', 'city', 'city VARCHAR(120) NULL');
CALL add_column_if_missing('organizations', 'contacts', 'contacts VARCHAR(255) NULL');
CALL add_column_if_missing('organizations', 'website_url', 'website_url VARCHAR(512) NULL');
CALL add_column_if_missing('organizations', 'social_links', 'social_links VARCHAR(512) NULL');
CALL add_column_if_missing('organizations', 'logo_url', 'logo_url VARCHAR(1024) NULL');
CALL add_column_if_missing('organizations', 'verified_at', 'verified_at TIMESTAMP NULL');

CALL add_column_if_missing('events', 'short_description', 'short_description VARCHAR(400) NULL');
CALL add_column_if_missing('events', 'full_description', 'full_description TEXT NULL');
CALL add_column_if_missing('events', 'purpose', 'purpose TEXT NULL');
CALL add_column_if_missing('events', 'city', 'city VARCHAR(120) NULL');
CALL add_column_if_missing('events', 'address', 'address VARCHAR(255) NULL');
CALL add_column_if_missing('events', 'category', 'category VARCHAR(120) NULL');
CALL add_column_if_missing('events', 'participation_format', 'participation_format VARCHAR(64) NULL');
CALL add_column_if_missing('events', 'skills_needed', 'skills_needed JSON NULL');
CALL add_column_if_missing('events', 'current_participants', 'current_participants INT NOT NULL DEFAULT 0');
CALL add_column_if_missing('events', 'organizer_contact', 'organizer_contact VARCHAR(320) NULL');
CALL add_column_if_missing('events', 'image_emoji', 'image_emoji VARCHAR(32) NULL');
CALL add_column_if_missing('events', 'image_url', 'image_url VARCHAR(1024) NULL');
CALL add_column_if_missing('events', 'volunteer_instructions', 'volunteer_instructions TEXT NULL');
UPDATE events
SET status = 'draft'
WHERE status IS NULL
   OR status NOT IN ('draft', 'published', 'in_progress', 'finished', 'cancelled');
ALTER TABLE events
  MODIFY status ENUM('draft', 'published', 'in_progress', 'finished', 'cancelled') NOT NULL DEFAULT 'draft';
CALL add_index_if_missing('events', 'idx_events_city', 'INDEX `idx_events_city` (`city`)');
CALL add_index_if_missing('events', 'idx_events_category', 'INDEX `idx_events_category` (`category`)');
CALL add_index_if_missing('events', 'idx_events_start', 'INDEX `idx_events_start` (`starts_at`)');

CALL add_column_if_missing('applications', 'volunteer_name', 'volunteer_name VARCHAR(200) NULL');
CALL add_column_if_missing('applications', 'volunteer_comment', 'volunteer_comment TEXT NULL');
CALL add_column_if_missing('applications', 'volunteer_skills', 'volunteer_skills JSON NULL');
CALL add_column_if_missing('applications', 'volunteer_rating_snapshot', 'volunteer_rating_snapshot DECIMAL(3,2) NULL');
CALL add_column_if_missing('applications', 'volunteer_experience_text', 'volunteer_experience_text VARCHAR(255) NULL');
CALL add_column_if_missing('applications', 'status_updated_at', 'status_updated_at TIMESTAMP NULL');
CALL add_index_if_missing(
  'applications',
  'idx_applications_event_status',
  'INDEX `idx_applications_event_status` (`event_id`, `status`)'
);

CALL add_column_if_missing('reviews', 'author_name', 'author_name VARCHAR(200) NULL');
CALL add_index_if_missing('reviews', 'idx_reviews_target', 'INDEX `idx_reviews_target` (`target_user_id`)');

CALL add_column_if_missing('chat_threads', 'volunteer_id', 'volunteer_id BINARY(16) NULL');
CALL add_column_if_missing('chat_threads', 'organizer_id', 'organizer_id BINARY(16) NULL');
CALL add_column_if_missing('chat_threads', 'updated_at', 'updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP');
CALL add_index_if_missing('chat_threads', 'idx_chat_threads_event', 'INDEX `idx_chat_threads_event` (`event_id`)');
CALL add_index_if_missing('chat_threads', 'idx_chat_threads_updated_at', 'INDEX `idx_chat_threads_updated_at` (`updated_at`)');

CALL add_column_if_missing('chat_messages', 'sender_name', 'sender_name VARCHAR(200) NULL');
CALL add_index_if_missing(
  'chat_messages',
  'idx_chat_messages_thread_created',
  'INDEX `idx_chat_messages_thread_created` (`thread_id`, `created_at`)'
);

CALL add_column_if_missing('notifications', 'title', 'title VARCHAR(200) NULL');
CALL add_column_if_missing('notifications', 'body', 'body TEXT NULL');
CALL add_column_if_missing('notifications', 'event_id', 'event_id BINARY(16) NULL');
CALL add_column_if_missing('notifications', 'thread_id', 'thread_id BINARY(16) NULL');
CALL add_column_if_missing('notifications', 'is_read', 'is_read BOOLEAN NOT NULL DEFAULT FALSE');
UPDATE notifications
SET type = 'system'
WHERE type IS NULL
   OR type NOT IN ('new_application', 'application_status_changed', 'new_message', 'system');
ALTER TABLE notifications
  MODIFY type ENUM('new_application', 'application_status_changed', 'new_message', 'system') NOT NULL;

DROP PROCEDURE IF EXISTS add_column_if_missing;
DROP PROCEDURE IF EXISTS add_index_if_missing;

-- ---------------------------------------------------------------------------
-- UUID helper + triggers (MySQL 5.7-safe)
-- ---------------------------------------------------------------------------

DROP FUNCTION IF EXISTS uuid_to_bin_swapped;
DROP TRIGGER IF EXISTS bi_users;
DROP TRIGGER IF EXISTS bi_organizations;
DROP TRIGGER IF EXISTS bi_events;
DROP TRIGGER IF EXISTS bi_applications;
DROP TRIGGER IF EXISTS bu_applications_status;
DROP TRIGGER IF EXISTS bi_participation;
DROP TRIGGER IF EXISTS bi_reviews;
DROP TRIGGER IF EXISTS bu_reviews_rating;
DROP TRIGGER IF EXISTS bi_chat_threads;
DROP TRIGGER IF EXISTS bi_chat_messages;
DROP TRIGGER IF EXISTS ai_chat_messages_touch_thread;
DROP TRIGGER IF EXISTS bi_notifications;
DROP TRIGGER IF EXISTS bi_audit_logs;
DROP TRIGGER IF EXISTS bi_directory_skills;
DROP TRIGGER IF EXISTS bi_directory_event_categories;

DELIMITER $$

CREATE FUNCTION uuid_to_bin_swapped(uuid_str CHAR(36))
RETURNS BINARY(16)
DETERMINISTIC
BEGIN
  DECLARE hex_uuid CHAR(32);
  SET hex_uuid = REPLACE(LOWER(uuid_str), '-', '');
  RETURN UNHEX(CONCAT(
    SUBSTRING(hex_uuid, 13, 4),
    SUBSTRING(hex_uuid, 9, 4),
    SUBSTRING(hex_uuid, 1, 8),
    SUBSTRING(hex_uuid, 17, 16)
  ));
END$$

CREATE TRIGGER bi_users
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
  IF NEW.skills IS NULL THEN
    SET NEW.skills = JSON_ARRAY();
  END IF;
  IF NEW.help_categories IS NULL THEN
    SET NEW.help_categories = JSON_ARRAY();
  END IF;
END$$

CREATE TRIGGER bi_organizations
BEFORE INSERT ON organizations
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
END$$

CREATE TRIGGER bi_events
BEFORE INSERT ON events
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
  IF NEW.skills_needed IS NULL THEN
    SET NEW.skills_needed = JSON_ARRAY();
  END IF;
END$$

CREATE TRIGGER bi_applications
BEFORE INSERT ON applications
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
  IF NEW.volunteer_skills IS NULL THEN
    SET NEW.volunteer_skills = JSON_ARRAY();
  END IF;
  IF NEW.status <> 'pending' AND NEW.status_updated_at IS NULL THEN
    SET NEW.status_updated_at = CURRENT_TIMESTAMP;
  END IF;
END$$

CREATE TRIGGER bu_applications_status
BEFORE UPDATE ON applications
FOR EACH ROW
BEGIN
  IF NEW.status <> OLD.status THEN
    SET NEW.status_updated_at = CURRENT_TIMESTAMP;
  END IF;
END$$

CREATE TRIGGER bi_participation
BEFORE INSERT ON participation
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
END$$

CREATE TRIGGER bi_reviews
BEFORE INSERT ON reviews
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
  IF NEW.rating < 1 OR NEW.rating > 5 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'rating must be between 1 and 5';
  END IF;
END$$

CREATE TRIGGER bu_reviews_rating
BEFORE UPDATE ON reviews
FOR EACH ROW
BEGIN
  IF NEW.rating < 1 OR NEW.rating > 5 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'rating must be between 1 and 5';
  END IF;
END$$

CREATE TRIGGER bi_chat_threads
BEFORE INSERT ON chat_threads
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
END$$

CREATE TRIGGER bi_chat_messages
BEFORE INSERT ON chat_messages
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
END$$

CREATE TRIGGER ai_chat_messages_touch_thread
AFTER INSERT ON chat_messages
FOR EACH ROW
BEGIN
  UPDATE chat_threads
  SET updated_at = NEW.created_at
  WHERE id = NEW.thread_id;
END$$

CREATE TRIGGER bi_notifications
BEFORE INSERT ON notifications
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
  IF NEW.payload IS NULL THEN
    SET NEW.payload = JSON_OBJECT();
  END IF;
END$$

CREATE TRIGGER bi_audit_logs
BEFORE INSERT ON audit_logs
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
  IF NEW.details IS NULL THEN
    SET NEW.details = JSON_OBJECT();
  END IF;
END$$

CREATE TRIGGER bi_directory_skills
BEFORE INSERT ON directory_skills
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
END$$

CREATE TRIGGER bi_directory_event_categories
BEFORE INSERT ON directory_event_categories
FOR EACH ROW
BEGIN
  IF NEW.id IS NULL THEN
    SET NEW.id = uuid_to_bin_swapped(UUID());
  END IF;
END$$

DELIMITER ;
