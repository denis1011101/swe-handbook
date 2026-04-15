1) Что такое SOLID

SOLID - это набор принципов ООП-дизайна, которые помогают делать код более понятным, гибким и удобным для изменения.

SOLID расшифровывается так:

- S - Single Responsibility Principle
- O - Open/Closed Principle
- L - Liskov Substitution Principle
- I - Interface Segregation Principle
- D - Dependency Inversion Principle

Главная идея: код должен быть проще менять без поломки уже существующего поведения.


2) S - Single Responsibility Principle

Принцип единственной ответственности.

Класс должен иметь одну основную причину для изменения.

Плохо:

```ruby
class OrderService
  def initialize(order)
    @order = order
  end

  def call
    calculate_total
    save_order
    send_email
  end

  def calculate_total
    @order.items.sum { |item| item.price }
  end

  def save_order
    @order.save!
  end

  def send_email
    OrderMailer.created(@order).deliver_now
  end
end
```

Класс одновременно:

- считает сумму
- сохраняет заказ
- отправляет email

Лучше:

```ruby
class OrderTotalCalculator
  def call(order)
    order.items.sum { |item| item.price }
  end
end

class OrderCreator
  def initialize(order, total_calculator: OrderTotalCalculator.new)
    @order = order
    @total_calculator = total_calculator
  end

  def call
    @order.total = @total_calculator.call(@order)
    @order.save!
    OrderMailer.created(@order).deliver_now
  end
end
```

Теперь расчёт суммы можно менять отдельно от создания заказа.

Важно: SRP не означает, что в классе должен быть только один метод.
Он означает, что у класса должна быть одна зона ответственности.


3) O - Open/Closed Principle

Принцип открытости/закрытости.

Код должен быть открыт для расширения, но закрыт для изменения.

Идея: если появляется новый вариант поведения, лучше добавить новый класс/объект, а не переписывать старый код с кучей `if`.

Плохо:

```ruby
class DiscountCalculator
  def call(user, amount)
    if user.vip?
      amount * 0.8
    elsif user.student?
      amount * 0.9
    else
      amount
    end
  end
end
```

Если появится новая скидка, придётся менять существующий класс.

Лучше:

```ruby
class VipDiscount
  def call(amount)
    amount * 0.8
  end
end

class StudentDiscount
  def call(amount)
    amount * 0.9
  end
end

class NoDiscount
  def call(amount)
    amount
  end
end

class DiscountCalculator
  def initialize(discount)
    @discount = discount
  end

  def call(amount)
    @discount.call(amount)
  end
end

DiscountCalculator.new(VipDiscount.new).call(100)
```

Теперь новый тип скидки можно добавить новым классом, не меняя `DiscountCalculator`.


4) L - Liskov Substitution Principle

Принцип подстановки Лисков.

Объект дочернего класса должен быть заменяем объектом родительского класса без поломки программы.

Иначе говоря: наследник не должен неожиданно ломать контракт родителя.

Плохо:

```ruby
class Bird
  def fly
    "flying"
  end
end

class Penguin < Bird
  def fly
    raise "Penguins cannot fly"
  end
end
```

Проблема: если код ожидает `Bird` и вызывает `fly`, то `Penguin` ломает ожидание.

Лучше:

```ruby
class Bird
end

class FlyingBird < Bird
  def fly
    "flying"
  end
end

class Sparrow < FlyingBird
end

class Penguin < Bird
end
```

Теперь летать умеют только те птицы, для которых это действительно часть контракта.

Смысл: не надо наследоваться от класса, если не можешь корректно поддержать его поведение.


5) I - Interface Segregation Principle

Принцип разделения интерфейсов.

Клиент не должен зависеть от методов, которые он не использует.

В Ruby нет интерфейсов как отдельной конструкции, но принцип всё равно работает через маленькие роли/контракты.

Плохо:

```ruby
class Report
  def export_pdf
    "pdf"
  end

  def export_csv
    "csv"
  end

  def send_email
    "email sent"
  end
end
```

Если части системы нужен только экспорт в CSV, ей не нужен объект с email-логикой и PDF.

Лучше:

```ruby
class CsvExporter
  def export(data)
    "csv"
  end
end

class PdfExporter
  def export(data)
    "pdf"
  end
end

class ReportSender
  def deliver(report)
    "email sent"
  end
end
```

Каждый объект даёт маленький понятный интерфейс.

Смысл: лучше несколько маленьких интерфейсов, чем один большой "универсальный" объект.


6) D - Dependency Inversion Principle

Принцип инверсии зависимостей.

Высокоуровневый код не должен жёстко зависеть от низкоуровневых деталей.
Оба должны зависеть от абстракции/контракта.

Проще: классу лучше передавать зависимость снаружи, а не создавать её внутри.

Плохо:

```ruby
class NotificationService
  def call(user, text)
    EmailSender.new.send_email(user.email, text)
  end
end
```

`NotificationService` жёстко привязан к `EmailSender`.
Если захотим отправлять SMS или мокать отправку в тестах, будет неудобно.

Лучше:

```ruby
class NotificationService
  def initialize(sender)
    @sender = sender
  end

  def call(user, text)
    @sender.deliver(user, text)
  end
end

class EmailSender
  def deliver(user, text)
    "send email to #{user.email}: #{text}"
  end
end

class SmsSender
  def deliver(user, text)
    "send sms to #{user.phone}: #{text}"
  end
end

NotificationService.new(EmailSender.new).call(user, "Hello")
NotificationService.new(SmsSender.new).call(user, "Hello")
```

`NotificationService` зависит не от конкретного класса, а от контракта: объект должен отвечать на метод `deliver`.

В Ruby это часто связано с duck typing.


7) Как SOLID связан с Ruby/Rails

В Rails принципы SOLID часто проявляются через:

- service objects
- form objects
- query objects
- policy objects
- serializers
- dependency injection
- маленькие классы с понятным публичным интерфейсом

Например:

```ruby
class CreateOrder
  def initialize(order:, payment_gateway:, notifier:)
    @order = order
    @payment_gateway = payment_gateway
    @notifier = notifier
  end

  def call
    @payment_gateway.charge(@order.total)
    @order.save!
    @notifier.order_created(@order)
  end
end
```

Такой код легче тестировать, потому что `payment_gateway` и `notifier` можно подменить тестовыми объектами.


8) Коротко для интервью

- SRP - у класса одна зона ответственности
- OCP - расширяем поведение новым кодом, а не переписыванием старого
- LSP - наследник должен быть полноценной заменой родителя
- ISP - лучше маленькие интерфейсы/роли, чем один большой универсальный объект
- DIP - зависим от абстракций/контрактов, а не от конкретных реализаций

Пример ответа:

SOLID - это набор принципов ООП-дизайна, которые помогают писать код, устойчивый к изменениям. SRP говорит про одну ответственность класса, OCP - про расширение без изменения старого кода, LSP - про корректное наследование, ISP - про маленькие интерфейсы, DIP - про зависимость от контрактов, а не от конкретных классов. В Ruby это часто реализуется через duck typing, dependency injection и небольшие сервисные объекты.
