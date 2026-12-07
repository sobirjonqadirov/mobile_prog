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