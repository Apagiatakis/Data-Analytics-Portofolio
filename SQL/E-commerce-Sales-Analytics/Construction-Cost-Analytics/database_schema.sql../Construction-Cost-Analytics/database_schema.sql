-- P01 Airport Carpark 
-- Import order: 01_portfolio_wbs.csv -> 02_actual_costs.csv -> 03_resources.csv -> 04_budget_revenue.csv
-- Important: actual_costs.portfolio_wbs refers ONLY to portfolio_wbs.portfolio_wbs.
-- budget_revenue.contract_wbs belongs to a DIFFERENT numbering system and is NOT a direct join key.
CREATE DATABASE IF NOT EXISTS construction_analytics CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE construction_analytics;

CREATE TABLE IF NOT EXISTS portfolio_wbs (
 project_id VARCHAR(10) NOT NULL,
 portfolio_wbs VARCHAR(20) NOT NULL,
 description TEXT,
 budget_quantity DECIMAL(20,6),
 uom VARCHAR(40),
 budget_at_completion DECIMAL(20,4),
 budget_unit_rate DECIMAL(20,6),
 final_quantity DECIMAL(20,6),
 final_cost DECIMAL(20,4),
 final_unit_rate DECIMAL(20,6),
 source_excel_row INT,
 PRIMARY KEY (project_id, portfolio_wbs)
);

CREATE TABLE IF NOT EXISTS actual_costs (
 transaction_id INT NOT NULL,
 project_id VARCHAR(10) NOT NULL,
 transaction_date DATE NOT NULL,
 description TEXT,
 resource_name VARCHAR(255),
 unit VARCHAR(40),
 quantity DECIMAL(20,6),
 rate DECIMAL(20,6),
 boq_no VARCHAR(50),
 total_cost DECIMAL(20,4) NOT NULL,
 portfolio_wbs VARCHAR(20) NOT NULL,
 source_excel_row INT,
 PRIMARY KEY (transaction_id),
 KEY idx_cost_date (transaction_date),
 KEY idx_cost_wbs (project_id, portfolio_wbs),
 CONSTRAINT fk_actual_portfolio FOREIGN KEY (project_id, portfolio_wbs)
   REFERENCES portfolio_wbs (project_id, portfolio_wbs)
);

CREATE TABLE IF NOT EXISTS resources (
 resource_id INT NOT NULL,
 resource_name VARCHAR(255),
 description TEXT,
 resource_type VARCHAR(10),
 unit VARCHAR(40),
 currency VARCHAR(10),
 base_rate DECIMAL(20,6),
 resource_category VARCHAR(100),
 source_excel_row INT,
 PRIMARY KEY (resource_id)
);

CREATE TABLE IF NOT EXISTS budget_revenue (
 project_id VARCHAR(10) NOT NULL,
 contract_wbs VARCHAR(20) NOT NULL,
 item_no VARCHAR(30),
 description TEXT,
 unit VARCHAR(40),
 tender_budget DECIMAL(20,4),
 tender_quantity DECIMAL(20,6),
 contract_quantity DECIMAL(20,6),
 tender_rate DECIMAL(20,6),
 tender_total DECIMAL(20,4),
 contract_total DECIMAL(20,4),
 source_excel_row INT,
 PRIMARY KEY (project_id, contract_wbs)
);
