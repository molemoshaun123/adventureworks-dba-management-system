# ðŸ—„ï¸ Enterprise Database Management & Monitoring System (AdventureWorks 2022)

**University of Limpopo â€” Final-Year Database Administration Group Project (Group 11)**  
**Module:** `SCOA031 / SCO031` (Database Administration Project 1, 2026)  
**Platform:** Microsoft SQL Server (T-SQL) | SQL Server Management Studio (SSMS) | SQL Server Agent | Database Mail  

---

## ðŸŽ¯ Project Overview

Appointed as Database Administrators (DBAs) for an enterprise operating on the **AdventureWorks 2022** database, **Group 11** designed, implemented, secured, optimized, and automated a complete database management and monitoring system.

> **Note on Collaboration & Privacy:** This was a collaborative group project (**Group 11**). Individual attendance registers and signed declaration forms have been omitted from this public repository to protect group members' personal details.

---

## ðŸ› ï¸ System Architecture & Implemented Modules (Parts A â€“ F)

| Part | Focus Area | Key Implementations | SQL Scripts |
|:---:|:---|:---|:---|
| **Part A** | **Stored Procedures & Automation** | Transactional CRUD (`sp_AddNewCustomer`, `sp_UpdateProductPrice`, `sp_ArchiveInactiveCustomers`) & parameterized reports (`sp_MonthlySalesReport`, `sp_Top10BestSellingProducts`, `sp_EmployeePerformanceSummary`) with `BEGIN TRANSACTION` and `TRY...CATCH` | [`SQL Scripts/PartA/`](SQL%20Scripts/PartA/) |
| **Part B** | **User Roles & Security (RBAC)** | Implemented `SalesRole`, `HRRole`, and `DBA_Role` using `GRANT`, `DENY`, and `REVOKE`; created role-mapped users and verified access restrictions via `EXECUTE AS USER` | [`SQL Scripts/PartB/`](SQL%20Scripts/PartB/) |
| **Part C** | **Performance Optimization** | Identified slow queries, created targeted indexes, rewrote inefficient queries using Execution Plans, and built monitoring procedures (long-running queries, DB size, index fragmentation) | [`SQL Scripts/PartC/`](SQL%20Scripts/PartC/) |
| **Part D** | **Backup & Recovery** | Implemented Full, Differential, and Transaction Log backups, documented a production backup schedule, and demonstrated full database restoration | [`SQL Scripts/PartD/`](SQL%20Scripts/PartD/) |
| **Part E** | **Triggers, Auditing & Email Alerts** | Created `AuditTable`, `INSERT`/`UPDATE`/`DELETE` DML triggers on `Customer` and `Product`, and configured **SQL Server Database Mail** (Gmail SMTP) with conditional alerts (>10% price changes & sensitive updates) | [`SQL Scripts/PartE/`](SQL%20Scripts/PartE/) |
| **Part F** | **Maintenance & Server Health** | Built maintenance procedures for index rebuild/reorganize and `DBCC CHECKDB` integrity checks, automated via **SQL Server Agent** scheduled jobs | [`SQL Scripts/PartF/`](SQL%20Scripts/PartF/) |

---

## ðŸ“¸ Practical Demonstrations & Visual Proof

### Part A: Stored Procedures (Data Management & Reporting)
| Adding New Customer | Updating Product Prices |
|:---:|:---:|
| ![Add New Customer](Demonstrations/PartA/adding%20new%20customer.png) | ![Update Product Prices](Demonstrations/PartA/update%20product%20prices.png) |

| Archiving Inactive Customers | Monthly Sales Report |
|:---:|:---:|
| ![Archive Inactive Customers](Demonstrations/PartA/archiving%20inactive%20customers.png) | ![Monthly Sales Report](Demonstrations/PartA/monthly%20sales%20report.png) |

| Top 10 Best-Selling Products | Employee Performance Summary |
|:---:|:---:|
| ![Top 10 Products](Demonstrations/PartA/top10%20best%20selling%20customer.png) | ![Employee Performance](Demonstrations/PartA/employee%20perfomance%20summary.png) |

---

### Part B: Role-Based Access Control (RBAC) & Security Testing
| Users & Roles Configuration | Access Granted (Authorized Role) | Access Denied (Restricted Data) |
|:---:|:---:|:---:|
| ![Users and Roles](Demonstrations/PartB/UsersRoles.png) | ![Access Granted](Demonstrations/PartB/access%20granted.png) | ![Access Denied](Demonstrations/PartB/denied%20access.png) |

---

### Part C: Performance Optimization & Monitoring
| Inefficient Query (Before) | Optimised Query (After) |
|:---:|:---:|
| ![Inefficient Query](Demonstrations/PartC/Inefficient_Query.png) | ![Optimised Query](Demonstrations/PartC/Optimised_Query.png) |

| Execution Plan / Performance Comparison | Monitoring Stored Procedures |
|:---:|:---:|
| ![Performance Comparison](Demonstrations/PartC/Performance_Comparison.png) | ![Monitoring Procedures](Demonstrations/PartC/Stored_Procedure_Demonstration.png) |

---

### Part D: Backup & Recovery
![Restore Demonstration](Demonstrations/PartD/Restore_Demonstration.png)

---

### Part E: Triggers, Audit Logging & Email Alerts
| Trigger & Audit Table Logging | Email Alerts (Database Mail) | Conditional Alert (>10% Price Change) |
|:---:|:---:|:---:|
| ![Trigger Demo](Demonstrations/PartE/Trigger_Demo.png) | ![Email Alerts](Demonstrations/PartE/Email_alerts.png) | ![Conditional Alert](Demonstrations/PartE/Conditional_Logic_Alert.jpg) |

---

### Part F: Maintenance & Server Health (`DBCC CHECKDB` & SQL Server Agent)
![Maintenance & Integrity Demo](Demonstrations/PartF/Maintenance_Integrity_demo.png)

---

## ðŸ“ Repository Structure

```text
adventureworks-dba-management-system/
â”œâ”€â”€ README.md                              # Project summary & visual demonstrations
â”œâ”€â”€ .gitignore                             # Git ignore rules
â”œâ”€â”€ Documentation/
â”‚   â””â”€â”€ GROUP 11 DOCUMENTATION.docx        # Full technical & operational DBA report
â”œâ”€â”€ Demonstrations/                        # Practical execution screenshots (Parts Aâ€“F)
â”‚   â”œâ”€â”€ PartA/ ... PartF/
â””â”€â”€ SQL Scripts/                           # Modular T-SQL implementation & test scripts
    â”œâ”€â”€ PartA/                             # Data management, reporting & test scripts
    â”œâ”€â”€ PartB/                             # Roles, permissions, users & RBAC tests
    â”œâ”€â”€ PartC/                             # Indexing, query optimization & monitoring
    â”œâ”€â”€ PartD/                             # Full, differential, log backups & restore
    â”œâ”€â”€ PartE/                             # AuditTable, triggers, Database Mail & alerts
    â””â”€â”€ PartF/                             # Maintenance procedures, DBCC & Agent jobs
```

> **Setup Note:** To enable Database Mail alerts in a local SQL Server instance, replace `<YOUR_GMAIL_APP_PASSWORD>` in `SQL Scripts/PartE/PartE_DatabaseMail.sql` with your own SMTP application password.

