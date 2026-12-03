1. Which belongs in shared_preferences?
Data	Store here?	Reason
Theme	Yes	Small setting represented by a boolean
Login token	Yes, technically	A small string value, although sensitive tokens should use secure storage instead
500 favourite people	No	Structured records need database queries, searching, and sorting
Last seed	Yes	A small string value

2. Misspell a key in one getter. Does the compiler complain? What does the user see?

No. Keys are ordinary strings, so the compiler cannot detect the typo. The getter reads a different key, receives null, and returns its default value. The user sees the wrong/default setting.

3. Where does Android store the values?

Use Android Studio's Device Explorer to inspect the app's shared preferences XML file under the application's shared preferences directory. The values are stored as XML key-value entries. The lab asks you to identify the actual file and inspect your four keys on your device.

4. What happens after uninstalling and reinstalling?

The app's local preferences are normally removed when the app is uninstalled. The settings therefore return to their defaults after reinstalling.




# Part 5 — SQLite Favourites

## 1. SQL interpolation vs whereArgs

If the search text is interpolated directly into an SQL string, searching for O'Brien can break the SQL statement because the apostrophe is interpreted as the end of a quoted string.

It can also create an SQL injection vulnerability if malicious input is inserted into the query.

Using whereArgs sends the search text as a parameter rather than SQL code. The database treats the input as data, so special characters are handled safely.

## 2. Why did the old database produce "no such column"?

The application originally created a version 1 database without the newer columns. Changing the CREATE TABLE statement does not modify an existing database.

Two possible solutions:

- Uninstall and reinstall the application, which deletes the old database.
- Increase the database version and use onUpgrade with ALTER TABLE to add the missing columns.

For a real application, migration is the correct solution because users should not lose their saved favourites.

## 3. Why store the entire Person instead of only the UUID?

The Random User API does not provide an endpoint to retrieve a person by UUID.

If only the UUID were stored, the application would need the original API response to display the person again.

Storing the complete Person allows the favourites screen to work offline and survive application restarts.

## 4. Birthday storage type

Birthday is stored as TEXT using DateTime.toIso8601String().

This preserves the date and time in a standard, readable format and allows it to be reconstructed using DateTime.parse().

Latitude and longitude use REAL because they are decimal numbers.

Age uses INTEGER, and nullable id_value uses TEXT.

## 5. App Inspection query

SQL query:

SELECT nat, COUNT(*)
FROM favourites
GROUP BY nat;

