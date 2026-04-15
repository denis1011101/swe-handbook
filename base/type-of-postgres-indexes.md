1) Что такое индекс

Индекс в PostgreSQL - это дополнительная структура данных, которая помогает быстрее находить строки в таблице.

Без индекса PostgreSQL часто делает sequential scan:

```sql
SELECT * FROM users WHERE email = 'alice@example.com';
```

То есть читает таблицу целиком и проверяет строки одну за другой.

С индексом PostgreSQL может быстрее найти нужные строки:

```sql
CREATE INDEX index_users_on_email ON users(email);
```

Важно: индекс ускоряет чтение, но замедляет запись.
При `INSERT`, `UPDATE`, `DELETE` PostgreSQL должен обновлять не только таблицу, но и индексы.


2) B-tree index

`B-tree` - основной и самый частый тип индекса в PostgreSQL.

Используется по умолчанию:

```sql
CREATE INDEX index_users_on_email ON users(email);
```

То же самое явно:

```sql
CREATE INDEX index_users_on_email ON users USING btree(email);
```

Хорошо подходит для:

- `=`
- `<`, `>`, `<=`, `>=`
- `BETWEEN`
- `ORDER BY`
- `MIN` / `MAX`
- prefix search через `LIKE 'abc%'`

Примеры:

```sql
SELECT * FROM users WHERE email = 'alice@example.com';

SELECT * FROM orders WHERE created_at >= '2026-01-01';

SELECT * FROM users ORDER BY created_at DESC LIMIT 20;
```

На собеседовании: если спрашивают “какой индекс выбрать обычно?” - почти всегда начать с `B-tree`.


3) Unique index

Уникальный индекс не только ускоряет поиск, но и запрещает дубликаты.

```sql
CREATE UNIQUE INDEX index_users_on_email ON users(email);
```

Теперь два пользователя с одинаковым email создать нельзя.

В Rails:

```ruby
add_index :users, :email, unique: true
```

Primary key тоже создаёт уникальный индекс:

```sql
CREATE TABLE users (
  id bigserial PRIMARY KEY
);
```

Важно: Rails validation `validates :email, uniqueness: true` не заменяет unique index.
Валидация может проиграть race condition, а unique index защищает на уровне БД.


4) Composite index

Составной индекс строится по нескольким колонкам.

```sql
CREATE INDEX index_orders_on_user_id_and_created_at
ON orders(user_id, created_at);
```

Подходит для запросов:

```sql
SELECT * FROM orders
WHERE user_id = 1
ORDER BY created_at DESC;
```

Порядок колонок важен.

Индекс `(user_id, created_at)` хорошо работает для:

```sql
WHERE user_id = 1

WHERE user_id = 1 AND created_at > '2026-01-01'
```

Но обычно не помогает так же хорошо для:

```sql
WHERE created_at > '2026-01-01'
```

Потому что первая колонка индекса - `user_id`.

Правило: в составном индексе первыми обычно ставят колонки, по которым фильтруют через `=`, потом колонки для диапазона и сортировки.


5) Partial index

Частичный индекс строится не по всей таблице, а только по части строк.

```sql
CREATE INDEX index_users_on_email_for_active_users
ON users(email)
WHERE active = true;
```

Подходит для запроса:

```sql
SELECT * FROM users
WHERE active = true AND email = 'alice@example.com';
```

Плюсы:

- индекс меньше
- быстрее обновляется
- лучше подходит, если часто ищем только по подмножеству данных

Частый пример:

```sql
CREATE INDEX index_orders_on_created_at_for_unpaid
ON orders(created_at)
WHERE paid = false;
```

Полезно, если неоплаченных заказов мало, а запросы по ним частые.

В Rails:

```ruby
add_index :orders, :created_at, where: "paid = false"
```


6) Functional index

Функциональный индекс строится не просто по колонке, а по выражению.

```sql
CREATE INDEX index_users_on_lower_email
ON users(LOWER(email));
```

Подходит для запроса:

```sql
SELECT * FROM users
WHERE LOWER(email) = LOWER('Alice@Example.com');
```

Если индекс есть только на `email`, но в запросе используется `LOWER(email)`, обычный индекс по `email` может не помочь.

В Rails:

```ruby
add_index :users, "LOWER(email)", name: "index_users_on_lower_email"
```


7) GIN index

`GIN` (Generalized Inverted Index) хорошо подходит для значений, внутри которых много элементов.

Частые случаи:

- full-text search
- `jsonb`
- массивы

Пример для `jsonb`:

```sql
CREATE INDEX index_events_on_payload
ON events USING gin(payload);
```

Запрос:

```sql
SELECT * FROM events
WHERE payload @> '{"type": "signup"}';
```

Пример для full-text search:

```sql
CREATE INDEX index_posts_on_search_vector
ON posts USING gin(to_tsvector('english', COALESCE(title, '') || ' ' || COALESCE(body, '')));
```

Запрос:

```sql
SELECT * FROM posts
WHERE to_tsvector('english', COALESCE(title, '') || ' ' || COALESCE(body, '')) @@ plainto_tsquery('ruby');
```

На собеседовании: `GIN` часто вспоминают для `jsonb`, массивов и полнотекстового поиска.


8) GiST index

`GiST` (Generalized Search Tree) - более общий тип индекса для сложных типов поиска.

Частые случаи:

- геоданные
- range types
- поиск пересечений
- nearest neighbor search

Пример с range:

```sql
CREATE INDEX index_bookings_on_period
ON bookings USING gist(period);
```

Запрос:

```sql
SELECT * FROM bookings
WHERE period && daterange('2026-01-01', '2026-01-10');
```

`&&` означает пересечение диапазонов.

На практике `GiST` часто встречается вместе с PostgreSQL range types и PostGIS.


9) BRIN index

`BRIN` (Block Range Index) хранит краткую информацию о диапазонах страниц таблицы.

Он маленький и полезен для очень больших таблиц, где данные физически примерно упорядочены.

Хороший пример - лог/события по времени:

```sql
CREATE INDEX index_events_on_created_at_brin
ON events USING brin(created_at);
```

Подходит для запроса:

```sql
SELECT * FROM events
WHERE created_at >= '2026-01-01';
```

Если строки в таблице примерно добавляются по `created_at`, `BRIN` может быть очень эффективным и занимать сильно меньше места, чем `B-tree`.

Минус: обычно менее точный, чем `B-tree`, и может читать лишние страницы.


10) Hash index

`Hash` index используется для проверок на равенство.

```sql
CREATE INDEX index_users_on_email_hash
ON users USING hash(email);
```

Подходит для:

```sql
WHERE email = 'alice@example.com'
```

Но на практике чаще используют `B-tree`, потому что он тоже хорошо работает для `=`, а ещё поддерживает сортировки и диапазоны.

На собеседовании: `Hash` есть, но в обычной разработке его выбирают редко.


11) Index for LIKE / ILIKE

Обычный `B-tree` может помочь для prefix search:

```sql
WHERE name LIKE 'Ali%'
```

Но не поможет для поиска с `%` в начале:

```sql
WHERE name LIKE '%lic%'
```

Для такого часто используют расширение `pg_trgm` и `GIN`/`GiST` индекс.

```sql
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX index_users_on_name_trgm
ON users USING gin(name gin_trgm_ops);
```

Запрос:

```sql
SELECT * FROM users
WHERE name ILIKE '%ali%';
```


12) Covering index

Covering index - индекс, который содержит все данные, нужные запросу.

В PostgreSQL для этого можно использовать `INCLUDE`.

```sql
CREATE INDEX index_orders_on_user_id_include_total
ON orders(user_id)
INCLUDE (total);
```

Запрос:

```sql
SELECT total FROM orders
WHERE user_id = 1;
```

PostgreSQL может выполнить index-only scan, если ему не нужно идти в саму таблицу.

Важно: index-only scan зависит не только от индекса, но и от visibility map. Поэтому он не гарантирован всегда.


13) Когда индекс может не использоваться

PostgreSQL может не использовать индекс, если:

- таблица маленькая
- запрос возвращает слишком много строк
- условие написано не так, как индекс
- статистика устарела
- используется функция, под которую нет functional index
- типы данных в условии не совпадают

Пример:

```sql
CREATE INDEX index_users_on_email ON users(email);
```

Этот запрос может использовать индекс:

```sql
SELECT * FROM users
WHERE email = 'alice@example.com';
```

А этот может не использовать обычный индекс по `email`:

```sql
SELECT * FROM users
WHERE LOWER(email) = 'alice@example.com';
```

Для второго нужен functional index по `LOWER(email)`.


14) Как проверять индекс

Использовать `EXPLAIN` или `EXPLAIN ANALYZE`.

```sql
EXPLAIN ANALYZE
SELECT * FROM users
WHERE email = 'alice@example.com';
```

Что смотреть:

- `Seq Scan` - последовательное чтение таблицы
- `Index Scan` - чтение через индекс
- `Index Only Scan` - чтение только из индекса
- `Bitmap Index Scan` / `Bitmap Heap Scan` - индекс используется, потом читаются страницы таблицы
- `cost` - оценка стоимости
- `actual time` - реальное время выполнения
- `rows` - оценка и фактическое количество строк

Важно: `EXPLAIN ANALYZE` реально выполняет запрос.
С `SELECT` обычно безопасно, а с `UPDATE` / `DELETE` нужно быть осторожным и запускать внутри транзакции с `ROLLBACK`.


15) Создание индекса на большой таблице

Обычный `CREATE INDEX` может заблокировать запись в таблицу на время построения индекса.

Для production часто используют:

```sql
CREATE INDEX CONCURRENTLY index_users_on_email
ON users(email);
```

Так индекс строится дольше, но меньше мешает обычной работе таблицы.

В Rails:

```ruby
class AddIndexToUsersEmail < ActiveRecord::Migration[7.0]
  disable_ddl_transaction!

  def change
    add_index :users, :email, algorithm: :concurrently
  end
end
```

Важно: `CREATE INDEX CONCURRENTLY` нельзя запускать внутри обычной транзакции.


16) Коротко для интервью

- `B-tree` - индекс по умолчанию, подходит для `=`, диапазонов, сортировки
- `Unique` - индекс + запрет дубликатов
- `Composite` - индекс по нескольким колонкам, порядок колонок важен
- `Partial` - индекс только по части строк
- `Functional` - индекс по выражению, например `LOWER(email)`
- `GIN` - `jsonb`, массивы, full-text search
- `GiST` - range types, геоданные, пересечения, nearest neighbor
- `BRIN` - очень большие таблицы с физически упорядоченными данными
- `Hash` - равенство, но на практике часто хватает `B-tree`
- `pg_trgm` + `GIN` - поиск через `ILIKE '%text%'`
- `CONCURRENTLY` - способ создать индекс на большой таблице с меньшей блокировкой записи

Пример ответа:

В PostgreSQL основной индекс - `B-tree`, он подходит для большинства обычных запросов: равенство, диапазоны, сортировка. Для уникальности используют unique index, для нескольких колонок - composite index, для части строк - partial index, для выражений вроде `LOWER(email)` - functional index. Для `jsonb`, массивов и full-text search часто используют `GIN`, для диапазонов и геоданных - `GiST`, для больших упорядоченных таблиц - `BRIN`. Проверять, используется ли индекс, нужно через `EXPLAIN ANALYZE`, а на больших production-таблицах индекс часто создают через `CREATE INDEX CONCURRENTLY`.
