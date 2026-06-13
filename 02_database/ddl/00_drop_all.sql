-- ============================================================
-- Script  : 00_drop_all.sql
-- Purpose : Drop all objects in crypto_dw (clean slate reset)
-- WARNING : DESTRUCTIVE — only run when you need a full reset
-- Usage   : Run BEFORE 01_create_database.sql to start fresh
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP DATABASE IF EXISTS crypto_dw;

SET FOREIGN_KEY_CHECKS = 1;
