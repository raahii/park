CREATE DATABASE IF NOT EXISTS ticket_manage_saas;
USE ticket_manage_saas;

-- Minimal schema to reproduce the article's optimizer behavior
CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  display_name VARCHAR(255) NOT NULL,
  deactivated_at DATETIME DEFAULT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS workspace_members (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  workspace_id INT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  INDEX idx_workspace_members_workspace_user (workspace_id, user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tickets (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  workspace_id INT UNSIGNED NOT NULL,
  assignee_id BIGINT UNSIGNED NOT NULL,
  priority TINYINT UNSIGNED NOT NULL DEFAULT 0,
  title VARCHAR(255) NOT NULL,
  deleted_at DATETIME DEFAULT NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  PRIMARY KEY (id),
  INDEX idx_tickets_assignee_id (assignee_id),
  INDEX idx_tickets_assignee_deleted_priority (assignee_id, deleted_at, priority),
  -- 記事中で後から追加したとされているもの
  INDEX idx_tickets_deleted_at (deleted_at),
  INDEX idx_tickets_workspace_deleted (workspace_id, deleted_at)
) ENGINE=InnoDB;
