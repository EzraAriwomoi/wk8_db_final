# Library Management System (MySQL)

This project implements a **Library Management System** using MySQL. It provides a complete relational database schema to manage books, authors, publishers, members, staff, loans, reservations, and fines.

The database ensures data integrity through **constraints**, **relationships**, **indexes**, **triggers**, and a **stored procedure** for managing members.

---

## 🎯 Features

* Manage **books, authors, publishers, and categories**.
* Track **physical book copies** with availability status.
* Register and manage **members** and **staff**.
* Record **book loans**, including due dates and returns.
* Handle **reservations** and **fines**.
* Enforce rules using **triggers** (e.g., prevent multiple active loans of the same copy).
* Includes a **view** for current active loans.
* Example **stored procedure** for registering members.

---

## 🗂️ Database Schema

Key entities and relationships:

* **Authors ↔ Books**: Many-to-Many (`book_authors` table)
* **Publishers → Books**: One-to-Many
* **Categories → Books**: One-to-Many
* **Books → Book Copies**: One-to-Many
* **Members ↔ Loans**: One-to-Many
* **Staff ↔ Loans**: One-to-Many
* **Books ↔ Reservations**: One-to-Many
* **Loans ↔ Fines**: One-to-One

---

## ⚙️ Setup Instructions

1. Clone/download this repository.
2. Open MySQL CLI or MySQL Workbench.
3. Run the provided SQL script:

   ```sql
   SOURCE library_management.sql;
   ```
4. The database `library_management` will be created with all tables, relationships, triggers, and procedures.

---

## 🧪 Example Queries

* **View all active loans:**

  ```sql
  SELECT * FROM current_loans;
  ```

* **Insert a new member using stored procedure:**

  ```sql
  CALL register_member('M1001', 'John', 'Doe', 'john.doe@email.com', '0712345678', '123 Main Street');
  ```

* **Check overdue loans:**

  ```sql
  SELECT l.loan_id, m.first_name, m.last_name, b.title, l.due_date
  FROM loans l
  JOIN members m ON l.member_id = m.member_id
  JOIN book_copies bc ON l.copy_id = bc.copy_id
  JOIN books b ON bc.book_id = b.book_id
  WHERE l.due_date < NOW() AND l.status = 'active';
  ```

---

## 📌 Deliverables

* `library_management.sql`: Full SQL script with schema, constraints, relationships, triggers, and stored procedure.
* `README.md`: Project documentation.

---

## 👨‍💻 Author

* Developed as part of a **Database Management Systems Assignment**.
