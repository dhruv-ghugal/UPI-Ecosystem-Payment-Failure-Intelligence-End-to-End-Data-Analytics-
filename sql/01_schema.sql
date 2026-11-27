-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS upi_intelligence;
USE upi_intelligence;

-- ==========================================
-- OFFICIAL NPCI TABLES
-- ==========================================

CREATE TABLE IF NOT EXISTS npci_monthly_stats (
    month_date DATE PRIMARY KEY,
    live_banks INT NOT NULL,
    volume_mn DECIMAL(12, 2) NOT NULL,
    value_cr DECIMAL(15, 2) NOT NULL
);

CREATE TABLE IF NOT EXISTS npci_uptime (
    month_date DATE PRIMARY KEY,
    uptime_pct DECIMAL(5, 2) NOT NULL,
    unscheduled_downtime_mins INT NOT NULL,
    status VARCHAR(50),
    incident_count INT NOT NULL
);

CREATE TABLE IF NOT EXISTS npci_bank_downtime (
    downtime_id INT AUTO_INCREMENT PRIMARY KEY,
    month_date DATE NOT NULL,
    bank_name VARCHAR(150) NOT NULL,
    incident_count INT NOT NULL,
    downtime_mins INT NOT NULL
);

-- ==========================================
-- SIMULATED TRANSACTION TABLES
-- ==========================================

CREATE TABLE IF NOT EXISTS sim_banks (
    bank_id INT PRIMARY KEY,
    bank_name VARCHAR(100) NOT NULL,
    bank_type VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS sim_failure_reasons (
    reason_code VARCHAR(10) PRIMARY KEY,
    failure_reason VARCHAR(100) NOT NULL,
    decline_category VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS sim_transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    transaction_timestamp DATETIME NOT NULL,
    transaction_amount DECIMAL(12, 2) NOT NULL,
    payer_bank_id INT NOT NULL,
    payee_bank_id INT NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    status VARCHAR(10) NOT NULL,
    reason_code VARCHAR(10),
    response_time_ms INT NOT NULL,
    is_retried TINYINT(1) NOT NULL,
    retry_recovered TINYINT(1) NOT NULL,
    FOREIGN KEY (payer_bank_id) REFERENCES sim_banks(bank_id),
    FOREIGN KEY (payee_bank_id) REFERENCES sim_banks(bank_id),
    FOREIGN KEY (reason_code) REFERENCES sim_failure_reasons(reason_code)
);

-- Verify all 6 tables were created
SHOW TABLES;