1) На уровне БД (например, PostgreSQL):

Shared (inclusive) vs Exclusive locks:

Shared lock (S-lock, читающая блокировка):

- Несколько транзакций могут держать одновременно
- Обычно защищает данные от изменения, но допускает совместимое чтение
- В PostgreSQL: `FOR SHARE`, `ACCESS SHARE`

Exclusive lock (X-lock, пишущая блокировка):

- Обычно только одна транзакция может держать такой lock на конкретном ресурсе
- Блокирует несовместимые операции со стороны других транзакций
- В PostgreSQL: `FOR UPDATE`, `ACCESS EXCLUSIVE`

Важно: совместимость зависит от конкретного уровня и типа lock. Например, `FOR UPDATE` блокирует изменение строки, но не блокирует обычный `SELECT`. А `ACCESS EXCLUSIVE` на таблицу блокирует практически всё, включая обычный `SELECT`.

Базовая матрица совместимости:

|  | Shared | Exclusive |
|--|--------|-----------|
| **Shared** | совместимы | не совместимы |
| **Exclusive** | не совместимы | не совместимы |

В Rails:

```ruby
# Optimistic locking - без реальной блокировки БД, через lock_version

# Pessimistic locking - реальный lock на уровне БД
User.lock.find(id) # SELECT ... FOR UPDATE
```

Row-level locks:

- FOR UPDATE - блокирует выбранные строки от изменения/удаления и несовместимых row locks; обычный SELECT не блокируется.

- FOR SHARE - shared-блокировка строк: другие могут читать и брать совместимые shared locks, но UPDATE/DELETE/SELECT FOR UPDATE будут ждать.

- FOR NO KEY UPDATE - слабее FOR UPDATE; используется, когда обновление не затрагивает ключевые поля.

- FOR KEY SHARE - самый мягкий вариант; защищает строку от удаления и изменения ключевых полей.

Пример FOR UPDATE:

```sql
-- transaction 1
BEGIN;
SELECT * FROM users WHERE id = 1 FOR UPDATE;

-- transaction 2
UPDATE users SET name = 'Bob' WHERE id = 1;
-- будет ждать, пока transaction 1 сделает COMMIT/ROLLBACK
```

При этом обычный SELECT не ждёт:

```sql
-- transaction 2
SELECT * FROM users WHERE id = 1;
-- выполнится сразу
```

Пример FOR SHARE:

```sql
-- transaction 1
BEGIN;
SELECT * FROM users WHERE id = 1 FOR SHARE;

-- transaction 2
SELECT * FROM users WHERE id = 1 FOR SHARE;
-- выполнится сразу, shared locks совместимы

UPDATE users SET name = 'Bob' WHERE id = 1;
-- будет ждать
```

Table-level locks:

- Обычный SELECT - ACCESS SHARE
- INSERT / UPDATE / DELETE - берут ROW EXCLUSIVE, но при этом UPDATE / DELETE ещё и row-level locks на конкретные строки
- ACCESS EXCLUSIVE - блокирует практически всё, включая обычные SELECT, но не каждый ALTER TABLE обязательно требует именно его, хотя многие важные операции требуют

Пример table-level lock:

```sql
-- transaction 1
BEGIN;
ALTER TABLE users ADD COLUMN archived boolean DEFAULT false;
-- часто требует ACCESS EXCLUSIVE

-- transaction 2
SELECT * FROM users;
-- может ждать, пока transaction 1 завершится
```

Advisory lock - приложение само управляет блокировкой через pg_advisory_lock(key)

Пример advisory lock:

```sql
-- transaction 1
SELECT pg_advisory_lock(42);
-- делаем работу, которую нельзя выполнять параллельно

-- transaction 2
SELECT pg_advisory_lock(42);
-- будет ждать освобождения lock с таким же ключом

-- transaction 1
SELECT pg_advisory_unlock(42);
```


2) Rails / ActiveRecord

Pessimistic locking - блокировка на уровне БД:

```ruby
User.transaction do
  user = User.lock.find(id) # SELECT ... FOR UPDATE
  user.update!(balance: user.balance - 100)
end
```

Optimistic locking - через колонку lock_version, без блокировки БД. При конфликте бросает StaleObjectError:

```ruby
# Достаточно добавить lock_version:integer в таблицу
user.save # raises ActiveRecord::StaleObjectError если версия устарела
```

Пример конфликта:

```ruby
user1 = User.find(id) # lock_version = 1
user2 = User.find(id) # lock_version = 1

user1.update!(name: "Alice") # lock_version становится 2
user2.update!(name: "Bob")   # ActiveRecord::StaleObjectError
```


3) Ruby (concurrency) - примитивы синхронизации в памяти одного Ruby-процесса

Mutex - взаимное исключение для потоков:

```ruby
mutex = Mutex.new

mutex.synchronize do
  # только один поток одновременно выполняет этот код
  counter += 1
end
```

Monitor как Mutex, но реентерабельный (один поток может войти несколько раз)

Semaphore - ограничивает количество одновременных вхождений (через гем concurrent-ruby)

```ruby
semaphore = Concurrent::Semaphore.new(5)

semaphore.acquire
begin
  # одновременно сюда попадут максимум 5 потоков
  call_external_api
ensure
  semaphore.release
end
```


4) Патологические состояния

Deadlock - два процесса / потока ждут друг друга бесконечно.
PostgreSQL умеет их детектить и откатывает одну транзакцию с ошибкой.

LiveLock - оба процесса активны, но постоянно уступают друг другу и прогресса нет.

Starvation - процесс постоянно вытесняется другими и никогда не получает ресурс


5) Коротко для интервью

- Shared lock - совместим с другими shared locks, обычно нужен для чтения/защиты от изменения
- Exclusive lock - блокирует несовместимые операции, обычно нужен для изменения данных
- Row-level locks - блокируют конкретные строки, например `FOR UPDATE`, `FOR SHARE`
- Table-level locks - блокируют таблицу на разных уровнях, например `ACCESS SHARE`, `ROW EXCLUSIVE`, `ACCESS EXCLUSIVE`
- `FOR UPDATE` - блокирует выбранные строки от изменения/удаления, но обычный `SELECT` не блокирует
- `ACCESS EXCLUSIVE` - самый жёсткий table lock, блокирует практически всё, включая обычный `SELECT`
- Advisory lock - ручная блокировка на уровне приложения через `pg_advisory_lock`
- Pessimistic locking в Rails - реальная блокировка в БД, например `User.lock.find(id)`
- Optimistic locking в Rails - контроль конфликтов через `lock_version`, без реальной блокировки строки заранее
- Mutex / Monitor / Semaphore - примитивы синхронизации внутри Ruby-процесса
- Deadlock - процессы ждут друг друга; PostgreSQL детектит и откатывает одну транзакцию
- Livelock - процессы активны, но прогресса нет
- Starvation - процесс долго не получает нужный ресурс

Пример ответа:

Блокировки нужны, чтобы несколько транзакций или потоков не ломали общие данные при параллельной работе. В PostgreSQL есть row-level locks, например `FOR UPDATE` и `FOR SHARE`, table-level locks вроде `ACCESS SHARE`, `ROW EXCLUSIVE`, `ACCESS EXCLUSIVE`, а также advisory locks, которыми приложение управляет само. В Rails pessimistic locking использует реальные блокировки БД через `SELECT ... FOR UPDATE`, а optimistic locking работает через колонку `lock_version` и ловит конфликт при сохранении. В Ruby для потоков используют `Mutex`, `Monitor` и `Semaphore`. Из проблем важно помнить `deadlock`, `livelock` и `starvation`.
