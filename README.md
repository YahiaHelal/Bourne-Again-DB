# Bourne-Again-DB

A lightweight command-line DBMS built entirely with Bash. It provides an interactive interface for managing databases and tables, with support for basic CRUD operations and data constraints.

## Getting Started

### Requirements

- Linux or a Unix-like environment
- Bash

### Installation

Clone the repository:

```bash
git clone https://github.com/YahiaHelal/Bourne-Again-DB.git
cd Bourne-Again-DB
```

Start the application:

```bash
cd main
bash main.sh
```

## Using Bourne-Again-DB

The application is menu-driven. Enter the number corresponding to the operation you want to perform. After each operation, the menu will be displayed again.

### 1. Create a Database

From the main menu:

1. Select **Create Database**.
2. Enter a name for your database.
3. The database will be created and added to the available databases.

### 2. Connect to a Database

1. Select **List Databases** to see the available databases.
2. Select **Connect to Database**.
3. Choose the database you want to work with.

Once connected, you will be presented with the database menu.

### 3. Create a Table

Select **Create Table** and follow the prompts:

1. Enter the table name.
2. Specify the number of fields.
3. For each field, enter its name, data type, and any applicable constraints.

Supported data types:

| Type | Description |
|---|---|
| `str` | String values |
| `num` | Numeric values |

Supported constraints:

| Constraint | Description |
|---|---|
| `pk` | Primary key — uniquely identifies each record |
| `uniq` | Prevents duplicate values |
| `nn` | Prevents NULL values |

### 4. Insert Records

Select **Insert Into Table**:

1. Choose the table.
2. Enter the values for the record in the order of the table's fields.
3. Follow the prompts to complete the insertion.

For example, if your table has the fields `name`, `age`, and `job`, you can enter:

```text
"Ahmed", 25, "Software Engineer"
```

**Keep in mind:**
- String values must be enclosed in double quotes.
- Numeric values should be entered without quotes.
- Leave a field empty to represent `NULL`, provided its constraints allow it.

### 5. Retrieve Records

Select **Select From Table**:

1. Choose the table.
2. Specify whether you want to retrieve all records or filter them using conditions.
3. If filtering, enter the conditions.

Conditions follow this format:

```text
field=value
```

For example:

```text
name="Ahmed"
```

You can specify multiple conditions by separating them with commas:

```text
name="Ahmed",age=25
```

All specified conditions must match for a record to be selected.

### 6. Update Records

Select **Update Table**:

1. Choose the table.
2. Specify the conditions identifying the records to update.
3. Enter the fields and their new values.

For example, you could use:

```text
name="Ahmed"
```

As the condition, then update:

```text
job="Backend Developer"
```

### 7. Delete Records

Select **Delete From Table**:

1. Choose the table.
2. Specify the conditions identifying the records to delete.
3. Confirm the operation if prompted.

For example:

```text
name="Ahmed",age=25
```

Only records matching all specified conditions will be targeted.

### 8. Other Operations

The database menu also provides:

- **List Tables:** Display all tables in the current database.
- **Drop Table:** Delete an existing table.
- **Back:** Return to the main menu.

From the main menu, you can also list or drop databases, or select **Quit** to exit the application.

## Future Improvements

Bourne-Again-DB is an evolving project. Some ideas for future development include:

- **TUI Interface:** Replace the basic numbered menus with a richer terminal interface using tools such as `ncurses` or `gum`.
- **SQL Parser:** Introduce SQL-like commands (`CREATE`, `INSERT`, `SELECT`, `UPDATE`, `DELETE`) instead of relying entirely on interactive prompts.
- **Advanced Queries:** Add support for operators such as `AND`, `OR`, `LIKE`, and comparison operators.
- **Improved Storage:** Explore more efficient storage formats and better data handling.
- **Additional Constraints:** Introduce features such as foreign keys and default values.
- **Testing:** Expand automated tests to improve reliability and catch regressions.

These are possible directions rather than implemented features.

## Contributing

Contributions are welcome! Whether it's fixing a bug, improving existing functionality, or introducing a new feature, your help is appreciated.

To contribute:

1. **Fork** the repository.
2. **Clone** your fork locally.
3. Create a branch for your changes:

   ```bash
   git checkout -b feature/your-feature-name
   ```

4. Make your changes and test them.
5. Commit your work with a descriptive message:

   ```bash
   git commit -m "Add: your feature description"
   ```

6. Push your branch and open a **Pull Request** against the main repository.

If you have an idea for a new feature or find a bug, feel free to open an issue first to discuss it.

Please keep contributions consistent with the existing Bash code style and structure, and keep changes focused and well documented.

## Notes

- Field names and values are case-sensitive.
- Multiple conditions are combined using AND logic.
- Commas inside quoted string values are not supported.
- Dropping a database or table permanently deletes its stored data.