## Link
```
https://innostars.web.app/program-board?programBoard.intern_id=4a1173a8-178a-43b0-9e19-2ae3d2500f37&programBoard.status_date_from=2026-12-01&programBoard.status_date_to=2026-12-01&item=82bf0827-1642-4ae6-adac-b7d2c2c6ac0c
```

## Problem statement
Using the demo database, write queries to:

- Output the number of movies in each category, sorted descending.
- Output the 10 actors whose movies rented the most, sorted in descending order.
- Output the category of movies on which the most money was spent.
- Print the names of movies that are not in the inventory. Write a query without using the IN operator.
- Output the top 3 actors who have appeared the most in movies in the “Children” category. If several actors have the same number of movies, output all of them.
- Output cities with the number of active and inactive customers (active - customer.active = 1). Sort by the number of inactive customers in descending order.
- Output the category of movies that have the highest number of total rental hours in the city (customer.address_id in this city) and that start with the letter “a”. Do the same for cities that have a “-” in them. Write everything in one query.
 

Important expected format:

- 1 file - 7 queries
- don't split 7 queries by 7 files

## How to run?

1. Clone the repository:
```bash
git clone https://github.com/pashk3r/pagila.git
cd pagila
```

2. Start the containers:
```bash
docker compose up -d
```

### Running the queries

```bash
docker cp sql_practice/queries.sql pagila:/tmp/queries.sql
docker exec -it pagila psql -U postgres -d pagila -f /tmp/queries.sql
```

pgAdmin is available at http://localhost:5050 (`admin@admin.com` / `root`). 
The default user is `postgres` and its password is `123456`.

### Stopping

```bash
docker compose down      # stop, data is kept
docker compose down -v   # stop and delete data
```