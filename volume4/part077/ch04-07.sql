-- AI Autonomous Cyber Defense System Build Manual
-- Volume 4, Part 77 — Chapter 4: Keeping Approval Reasons in the Audit Log
-- Section: 4.6 Adding the Column to the Production DB
-- Run on: VM 230
-- Script 7 of chapter 4 in this part

ALTER TABLE audit_logs ADD COLUMN reason TEXT;
