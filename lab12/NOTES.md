# Lab 12 — Part 1

1. Both seeded runs returned the same three names in order. The unseeded runs differed. A fixed seed makes paging and tests repeatable.
2. location.coordinates is nested, latitude is a number sent as text, and login.uuid identifies each person.
3. Across 20 US, GB and NL profiles, the postcode types were int and String.
4. With seed=lab12 and gender=female, the API returned 2 male, 1 female.
5. The response gives no total, so Load more can request the next page but cannot predict the last one.

## Part 2

1. Latitude arrives as text. `as double` fails on a string, while `double.parse()` converts it.
2. The app only needs `login.uuid`. Ignoring passwords and hashes keeps unnecessary sensitive fields out of the model and database.

## Part 3

1. Retry keeps the seed to recover the same list. Refresh changes the seed to load new people.
2. The list response includes each person's details, so tapping a row can pass the Person directly.

## Part 4 — Settings

1. Theme and seed are small settings that fit shared_preferences. A login token needs secure storage. A list of 500 favourites belongs in SQLite so it can be searched and sorted.
2. A misspelled key compiles. The getter reads a different key and returns its default value.
3. The app uses four keys: dark_mode, page_size, nationalities, and seed. The restart test rebuilt the app and verified the saved theme, page size, nationality, and refreshed seed.
4. I verified persistence with automated tests. Device Explorer inspection and the uninstall/reinstall check are pending.

## Part 5 — SQLite favourites

1. Birthday is stored as UTC ISO 8601 TEXT so it can be parsed back into a DateTime. Coordinates use REAL and the optional ID uses nullable TEXT.
2. The apostrophe in O'Brien can break a quoted SQL string. Using LIKE ? with whereArgs passes the whole name as data. The search test passed.
3. Editing CREATE TABLE only affects new databases. Reinstalling can recreate a development database but loses local data. An installed app should use a versioned migration to preserve rows.
4. Saving the whole person lets favourites and their details open offline. A UUID alone would not supply the name, address, or contact details.
5. All 11 tests passed. The migration test preserved a version 1 favourite, added a note in version 2, and found the same note after reopening the database.

## Final checkpoint questions

1. people_api.dart decodes the HTTP body into a Map. people_page.dart reads results, and person.dart converts each entry into a Person. favourites_db.dart saves Person.toMap() as a SQLite row. On reopening, Person.fromMap() rebuilds the person, FavouritesCubit emits FavouritesLoaded, and the favourites screen displays the list.
2. The network supplies fresh people. shared_preferences remembers small choices such as page size. SQLite stores searchable favourites that remain available offline.
3. The seed identifies a repeatable list. The page number selects the next group within it. Saving the seed lets the app reopen the same first page.
4. onCreate runs for a new database. onUpgrade runs when an existing database opens at a higher version. Reinstalling can erase saved favourites and notes.
5. SQL placeholders keep values such as O'Brien separate from SQL syntax. Preference-key constants prevent a typo from silently reading a different setting.