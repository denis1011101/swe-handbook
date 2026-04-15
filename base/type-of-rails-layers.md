1) Типичные слои Rails-приложения

Rails из коробки строится вокруг MVC:

- Model - данные, бизнес-правила, связи, валидации
- View - отображение данных пользователю
- Controller - принимает HTTP-запрос, вызывает нужную логику, отдаёт ответ

Но в реальных приложениях часто появляются дополнительные слои:

- Service objects
- Query objects
- Form objects
- Data objects / DTOs
- Jobs
- Mailers
- Policies
- Serializers
- Presenters / Decorators

Идея: не складывать всю логику в модели и контроллеры.


2) Routes

Routes описывают, какой URL в какой controller/action попадёт.

```ruby
resources :users, only: [:index, :show, :create]
```

Пример:

```text
GET /users/1 -> UsersController#show
```

Routes не должны содержать бизнес-логику.
Их задача - связать HTTP-запрос с нужным endpoint.


3) Controllers

Controller - тонкий слой между HTTP и бизнес-логикой.

Обычно отвечает за:

- получить params
- проверить авторизацию
- вызвать model/service/query
- выбрать response: HTML, JSON, redirect, error

Пример:

```ruby
class OrdersController < ApplicationController
  def create
    order = CreateOrder.new(order_params).call

    render json: order, status: :created
  end

  private

  def order_params
    params.require(:order).permit(:user_id, :product_id)
  end
end
```

Контроллер не должен содержать сложную бизнес-логику.
Если action разрастается, логику часто выносят в service object.


4) Models

Model в Rails обычно наследуется от `ApplicationRecord` и работает с таблицей в БД.

Обычно отвечает за:

- связи
- валидации
- scopes
- простые бизнес-правила, близкие к данным

```ruby
class User < ApplicationRecord
  has_many :orders

  validates :email, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
end
```

Модель не должна превращаться в God object.
Если в ней слишком много логики разных сценариев, часть можно вынести в services, queries, policies и другие объекты.


5) Views

View отвечает за отображение.

В обычном Rails-приложении это ERB-шаблоны:

```erb
<h1><%= @user.name %></h1>
```

View не должна содержать сложную бизнес-логику.
В ней лучше оставлять простое отображение и минимальные условия.

Если формат ответа JSON, вместо view могут использовать:

- Jbuilder
- serializers
- presenters
- API render через `as_json`


6) Service objects

Service object выносят отдельный бизнес-сценарий.

Например:

- создать заказ
- провести оплату
- зарегистрировать пользователя
- синхронизировать данные с внешним API

```ruby
class CreateOrder
  def initialize(user:, product:)
    @user = user
    @product = product
  end

  def call
    Order.create!(user: @user, product: @product)
  end
end
```

Хороший service object обычно:

- имеет понятное имя действия
- имеет один публичный метод, часто `call`
- инкапсулирует один use case


7) Query objects

Query object выносит сложный запрос к БД.

```ruby
class ActiveUsersQuery
  def call
    User.where(active: true).order(created_at: :desc)
  end
end
```

Полезно, когда:

- сложный SQL/ActiveRecord-запрос
- запрос переиспользуется
- модель перегружена scopes

Scopes хороши для простых условий.
Query object удобнее для сложных выборок.


8) Form objects

Form object используют, когда форма не совпадает один к одному с одной моделью.

Например:

- регистрация создаёт `User` и `Profile`
- форма принимает поля для нескольких моделей
- нужны отдельные validations для конкретного сценария

```ruby
class RegistrationForm
  include ActiveModel::Model

  attr_accessor :email, :name

  validates :email, presence: true
  validates :name, presence: true

  def save
    return false unless valid?

    User.create!(email: email, name: name)
  end
end
```


9) Data objects / DTO / Context objects

Data object или DTO (Data Transfer Object) - простой объект для передачи подготовленных данных между слоями.

В Rails это не встроенный обязательный слой, а обычный PORO.

Используют, когда нужно:

- собрать данные из нескольких моделей
- подготовить структуру для внешнего API
- подготовить данные для LLM/prompt
- не передавать ActiveRecord-модель туда, где нужна стабильная структура
- отделить формат данных от БД и UI

Пример для LLM:

```ruby
class UserLlmContext
  attr_reader :id, :name, :role, :last_orders

  def initialize(user)
    @id = user.id
    @name = user.name
    @role = user.role
    @last_orders = user.orders.order(created_at: :desc).limit(5).map do |order|
      {
        id: order.id,
        total: order.total,
        created_at: order.created_at.to_date.iso8601
      }
    end
  end

  def to_h
    {
      id: id,
      name: name,
      role: role,
      last_orders: last_orders
    }
  end
end
```

Использование:

```ruby
context = UserLlmContext.new(user).to_h
LlmClient.new.call(context)
```

Плюс такого объекта: LLM-клиент получает уже готовые данные и не знает ничего про ActiveRecord, associations и внутреннюю схему БД.

Важно: data object обычно не должен делать сложный бизнес-сценарий.
Если он сам проводит оплату, отправляет email или меняет много моделей - это уже больше похоже на service object.


10) Jobs

Job - фоновая задача.

Используют для работы, которую не нужно выполнять прямо в HTTP-запросе:

- отправка email
- тяжёлые вычисления
- импорт/экспорт
- запросы к внешним API

```ruby
class SendWelcomeEmailJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find(user_id)
    UserMailer.welcome(user).deliver_now
  end
end
```

Запуск:

```ruby
SendWelcomeEmailJob.perform_later(user.id)
```


11) Mailers

Mailer отвечает за email.

```ruby
class UserMailer < ApplicationMailer
  def welcome(user)
    @user = user

    mail(to: @user.email, subject: "Welcome")
  end
end
```

Mailer лучше не нагружать бизнес-логикой.
Он должен подготовить письмо и отправить его.


12) Policies

Policy отвечает за авторизацию: кто что может делать.

Например, через Pundit:

```ruby
class OrderPolicy
  def initialize(user, order)
    @user = user
    @order = order
  end

  def show?
    @user.admin? || @order.user_id == @user.id
  end
end
```

Контроллер спрашивает policy, а не держит правила доступа внутри себя.


13) Serializers

Serializer отвечает за форму JSON-ответа.

```ruby
class UserSerializer
  def initialize(user)
    @user = user
  end

  def as_json
    {
      id: @user.id,
      email: @user.email
    }
  end
end
```

Полезно, чтобы не смешивать модель и внешний API-формат.


14) Presenters / Decorators

Presenter или decorator готовит данные для отображения.

Например:

```ruby
class UserPresenter
  def initialize(user)
    @user = user
  end

  def display_name
    @user.name.presence || @user.email
  end
end
```

Используют, когда логика нужна только для UI и не должна жить в модели.


15) Migrations

Migration описывает изменение структуры БД.

```ruby
class AddEmailToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :email, :string
    add_index :users, :email, unique: true
  end
end
```

Migrations меняют схему:

- таблицы
- колонки
- индексы
- constraints

Бизнес-логику в migrations лучше не держать.


16) Коротко для интервью

- Routes - связывают URL с controller/action
- Controller - тонкий HTTP-слой: params, auth, вызов логики, response
- Model - данные, связи, validations, scopes, простые правила рядом с данными
- View - отображение HTML или шаблон ответа
- Service object - отдельный бизнес-сценарий/use case
- Query object - сложный или переиспользуемый запрос к БД
- Form object - форма и validations, когда сценарий не равен одной модели
- Data object / DTO - подготовленная структура данных для передачи между слоями, API или LLM
- Job - фоновая задача
- Mailer - email
- Policy - авторизация
- Serializer - JSON/API-представление
- Presenter / Decorator - подготовка данных для UI
- Migration - изменение схемы БД

Пример ответа:

В Rails базовая архитектура - MVC: model работает с данными и бизнес-правилами, view отвечает за отображение, controller принимает HTTP-запрос и отдаёт ответ. В реальных приложениях контроллеры и модели стараются не раздувать, поэтому вводят дополнительные слои: service objects для бизнес-сценариев, query objects для сложных запросов, form objects для сложных форм, data objects/DTO для передачи подготовленной структуры данных, jobs для фоновых задач, policies для авторизации и serializers для API-ответов. Например, для LLM удобно собрать отдельный context object, который превращает ActiveRecord-данные в стабильный hash для prompt/API. Хорошая идея - держать контроллеры тонкими, модели не превращать в God objects, а логику раскладывать по объектам с понятной ответственностью.
