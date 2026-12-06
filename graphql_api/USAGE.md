# Использование GraphQL API

## Запуск

PostgreSQL должен быть запущен. Из корня репозитория:

```bash
cd graphql_api
bin/rails server -b 127.0.0.1 -p 4000
```

Не закрывай терминал. Остановка — Ctrl+C. Rails REST из первой работы — 3000, Sinatra — 4567, новый GraphQL — 4000. У приложений отдельные базы: данные между ними не синхронизируются.

Если PostgreSQL после перезапуска WSL не работает, восстанови временный каталог и запусти существующий кластер:

```bash
sudo install -d -o postgres -g postgres -m 2775 /run/postgresql
sudo -u postgres pg_ctl -D /var/lib/postgres/data -l /var/lib/postgres/postgresql.log start
pg_isready -h 127.0.0.1 -p 5432
```

initdb повторять не нужно. Если сервер уже запущен, повторно pg_ctl не требуется.

## 1. Показать редактор GraphiQL

Открой http://localhost:4000/graphiql. Слева запрос, справа ответ, есть подсказки полей. Начни с:

```graphql
{ testField }
```

Выполни Ctrl+Enter. Ответ: {"data":{"testField":"Hello World!"}}. Это проверка GraphQL без чтения предметных данных.

## 2. Список и выбор нужных полей

```graphql
{ trips(size: 5) { id title } }
```

Добавь currency и startsOn:

```graphql
{ trips(size: 5) { id title currency startsOn } }
```

Пояснение: клиент сам выбирает поля ответа, адрес /graphql остаётся тем же. size ограничивает число объектов, в БД они сортируются по id. Пример фильтра: trips(title: "2027", city: "Tokyo").

## 3. Одна поездка и вложенные связи

Возьми реальный ID из списка. Например, если он равен 1:

```graphql
{
  trip(id: "1") {
    id title
    user { name email }
    destinations(size: 5) { id city country description }
    activities { id title startsAt }
    expenses { id title amount currency }
    budgetAmount spentAmount remainingAmount
  }
}
```

Один GraphQL-запрос получает связанные данные. Число SQL-запросов при увеличении числа поездок не растёт линейно: связи загружаются пакетно через Dataloader.

## 4. Создать пользователя — mutation

```graphql
mutation {
  createUser(input: {
    name: "Demo"
    email: "graphql-demo@example.test"
    interests: "museums"
    bio: "Путешествую самостоятельно"
  }) {
    user { id name email }
    errors
  }
}
```

Запомни id. При повторном запросе с тем же email errors сообщит о неуникальности: поменяй email.
## 5. Создать поездку

Подставь userId созданного пользователя:

```graphql
mutation {
  createTrip(input: {
    userId: "1"
    title: "Поездка GraphQL"
    startsOn: "2027-04-01"
    endsOn: "2027-04-10"
    budgetAmount: "15000.25"
    currency: "RUB"
    timeZone: "Europe/Moscow"
  }) {
    trip { id title startsOn endsOn budgetAmount }
    errors
  }
}
```

Ответ содержит id поездки, errors пустой. Повтори запрос списка — запись сохранилась. Можно открыть http://localhost:4000/api/v1/trips и увидеть её через REST того же приложения.

## 6. Добавить направление

Подставь tripId новой поездки:

```graphql
mutation {
  createDestination(input: {
    tripId: "1"
    country: "Japan"
    city: "Osaka"
    arrivalOn: "2027-04-03"
    departureOn: "2027-04-05"
    description: "Прогулки по Осаке"
  }) {
    destination { id city country trip { id title } }
    errors
  }
}
```

Повтори запрос trip(id: ...) { destinations { city } }.
## 7. Показать ошибки

- Неизвестный trip ID → data.trip=null и errors с кодом NOT_FOUND.
- Неверное имя поля, например unknownField → errors схемы, без выполнения мутации.
- Email "bad", отрицательный budgetAmount или конец поездки раньше начала → errors внутри payload мутации, запись не создаётся.
- Направление за пределами поездки → ошибки валидации.
- size: 0 или size: 101 → BAD_USER_INPUT.

GraphQL часто возвращает HTTP 200 даже при ошибке запроса или бизнес-валидации — нужно смотреть data и errors. Неверный JSON/формат variables/синтаксис запроса возвращает 400. Мутация через GET запрещена (405), чтобы чтение URL не меняло БД.

## Postman

Импортируй docs/kicktripp-graphql.postman_collection.json через Import → выбор JSON-файла. Это 8 запросов без скриптов. base_url уже http://localhost:4000. user_id, trip_id и destination_id сначала проверь по ответам; после создания пользователя и поездки ID меняются вручную в переменных коллекции. email также можно изменить для повторного создания.

Все операции, кроме первого GET testField, отправляются POST на один /graphql. Body → raw → JSON содержит query и variables. Это стандартный HTTP-запрос; отдельная вкладка GraphQL в Postman не обязательна.

Пример тела:

```json
{"query":"query($id: ID!) { trip(id: $id) { id title } }","variables":{"id":"1"}}
```

Без переменных тоже можно: {"query":"{ trips { id title } }"}. Запросы с переменными в GraphiQL требуют заполнить панель Variables JSON-объектом.

## Где искать код

| Что спросили | Файл |
|---|---|
| Вход HTTP | config/routes.rb и app/controllers/graphql_controller.rb |
| Схема | app/graphql/kicktripp_graphql_schema.rb |
| Query, аргументы | app/graphql/types/query_type.rb |
| Поля Trip и связи | app/graphql/types/trip_type.rb |
| Создание поездки | app/graphql/mutations/create_trip.rb |
| Создание направления | app/graphql/mutations/create_destination.rb |
| Защита от N+1 | app/graphql/sources/association.rb |
| Бизнес-валидации | app/models/ |
| Данные для примеров | db/seeds.rb |
| Проверки | test/integration/graphql_test.rb |

## Команды и сделанные шаги

Проект создан как отдельная копия существующего Rails API без секретов, установленных гемов и данных БД. Настроены отдельные базы и .env. Затем добавлены graphql/graphiql-rails/sprockets-rails и выполнено:

```bash
bundle install
bin/rails generate graphql:install --skip-graphiql
bin/rails db:migrate
RAILS_ENV=test bin/rails db:migrate
bin/rails db:seed
bin/rails zeitwerk:check
bin/rails routes
bin/rails test
```

Автоматический mount GraphiQL генератор пропускает в API-only проекте. Здесь он добавлен вручную, вместе с Sprockets для локальных JS/CSS, и работает только в development. Используются современные классы GraphQL::Schema/Types/Mutations; старый .define DSL из примеров не копировался.

Краткое описание:

> Я добавил GraphQL к предметной модели kicktripp в отдельном Rails API-проекте. Описал типы и связи, запросы с аргументами и мутации, проверил сохранение данных в PostgreSQL. Клиент выбирает необходимые поля, а связанные объекты загружаются пакетно. REST остаётся для сравнения, запросы проверяются в GraphiQL и Postman.

Скриншоты редактора и ответов нужно сделать самостоятельно. Авторизация и production-развёртывание в эту работу не входят.
