# kicktripp — GraphQL API

Самостоятельное Rails API-приложение с GraphQL, PostgreSQL и GraphiQL. Основано на моделях и REST API kicktripp, но использует отдельные базы. Исходные rails_api и sinatra_api не меняются.

## Запуск в настроенном окружении

Из корня репозитория:

```bash
cd graphql_api
bin/rails server -b 127.0.0.1 -p 4000
```

Оставь терминал открытым. Открой **http://localhost:4000/graphiql** — это редактор GraphQL-запросов в браузере. Вставь слева запрос и нажми кнопку выполнения (или Ctrl+Enter):

```graphql
{
  trips(size: 5) {
    id
    title
    destinations { id city country }
  }
}
```

Справа появится JSON с data. Чтобы получить другие поля, добавь их в запрос. Адрес API для Postman — **http://localhost:4000/graphql**. GraphiQL доступен только в development; сам API возвращает JSON и не имеет пользовательского frontend.

## Возможности

- Rails API-only, PostgreSQL, модели, связи, миграции, seeds и REST из предыдущего проекта.
- Реально выполнен генератор graphql:install. Схема app/graphql/kicktripp_graphql_schema.rb и современные классы типов.
- testField, списки и отдельные записи по ID: users/user, trips/trip, destinations/destination, places/place, activities/activity, expenses/expense, participations/participation.
- Вложенные связи; аргумент size (по умолчанию 15, от 1 до 100) и порядок по id. Для trips есть фильтры title/city.
- Мутации createUser, createTrip, createDestination с валидацией и проверкой сохранения.
- GET/POST /graphql; мутации только через POST. GraphiQL с локальными ассетами через graphiql-rails и Sprockets, без загрузки редактора с CDN.
- Dataloader для ассоциаций и тест постоянного числа SQL-запросов при росте списка родителей.


## Первоначальная настройка / новая копия

Ruby 3.4.13, Rails 8.1.4.1, PostgreSQL. Роль kicktripp_rails уже используется локальным Rails-проектом; GraphQL имеет собственные базы:

```bash
sudo -u postgres createdb -O kicktripp_rails kicktripp_graphql_development
sudo -u postgres createdb -O kicktripp_rails kicktripp_graphql_test
```

В graphql_api:

```bash
bundle config set --local path vendor/bundle
bundle install
cp -n .env.example .env
```

Заполни пароль роли БД в локальном .env. Роль PostgreSQL должна существовать; если она уже создана для Rails API, используйте её пароль. Базы и роль повторно создавать не нужно.

```bash
bin/rails db:migrate
RAILS_ENV=test bin/rails db:migrate
bin/rails db:seed
bin/rails routes
bin/rails test
```

Seeds повторяемые: две поездки, три направления и связанные демонстрационные данные. В test seeds не загружаются. Production не настроен.

## Примеры использования

- [Пошаговая памятка: GraphiQL, Postman, запросы и мутации](USAGE.md).
- [Готовые GraphQL-запросы](examples/).
- [Коллекция Postman: 8 запросов без скриптов](../docs/kicktripp-graphql.postman_collection.json).

В GraphQL поля пишутся camelCase: startsOn, userId, createTrip. ID возвращаются строками. Мутации используют input и возвращают объект плюс errors. Денежные суммы — десятичные строки, даты — ISO. Бизнес-валидации исходных моделей и мягкое удаление сохранены. Учебный API без аутентификации; конкурентные изменения разных ресурсов не защищены общей блокировкой плана.

[Официальная установка graphql-ruby](https://graphql-ruby.org/development/getting_started.html), [GraphiQL Rails](https://github.com/rmosolgo/graphiql-rails).

Проверено: **25 тестов, 228 утверждений, без ошибок**; восемь сценариев коллекции прошли через настоящий HTTP. GraphiQL HTML, локальные JS/CSS и полный запрос introspection проверены. Скриншоты интерфейса пользователь делает самостоятельно.
