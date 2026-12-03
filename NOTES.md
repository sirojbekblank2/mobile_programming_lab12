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