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

1. Without isClosed, the Cubit could emit a state after being closed, causing a StateError.

2. isA checks the state type without requiring object equality. Equatable or overriding == and hashCode would allow states to be compared by value.

## Part 5

Tested phone and laptop searches with a 3000 ms delay.
Only laptop results appeared.

## Checkpoint Questions

1. String → Map (product_api.dart) → Product (product.dart, product_page.dart) → ProductsLoaded (products_cubit.dart) → UI (products_screen.dart, product_tile.dart).

2. HTTP errors, timeouts, connection failures and invalid JSON
   become ApiException and produce ProductsError.
   Pagination errors preserve loaded products.

3. Cubit for simple actions like loading and refreshing.
   Bloc for event-driven search and concurrency control.

4. restartable() cancels previous handlers.
   Default concurrency may display outdated results.

5. Separation of concerns and type safety.