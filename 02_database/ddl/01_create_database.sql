-- ============================================================
-- Script  : 01_create_database.sql
-- Purpose : Create the crypto_dw database
-- Engine  : MySQL 8.0+
-- Charset : utf8mb4 (full Unicode support)
-- Run     : First script — execute before all others
-- ============================================================

CREATE DATABASE IF NOT EXISTS crypto_dw
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE crypto_dw;
