## Part 1

1. Number: price
   List of strings: tags
   Nested object: dimensions
   List of objects: reviews

2. Status: 404 Not Found
   Body: {"message":"Product with id '0' not found"}

## Part 2

1. Casting an integer using `as double` causes a TypeError at runtime, not compile time.

2. A saved fixture makes tests repeatable and independent of network availability and API changes.

3. Missing brand defaults to null, and missing tags defaults to an empty list.

## Part 4

1. Without isClosed, the Cubit could emit a state after
   being closed, causing a StateError.

2. isA checks the state type without requiring object
   equality. Equatable or overriding == and hashCode
   would allow states to be compared by value.