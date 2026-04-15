1) Что такое ООП

ООП (Object-Oriented Programming) - подход, где программа строится вокруг объектов.

Объект объединяет:

- состояние - данные объекта
- поведение - методы, которые работают с этими данными

```ruby
class User
  def initialize(name)
    @name = name
  end

  def greeting
    "Hello, #{@name}"
  end
end

user = User.new("Alice")
user.greeting
```

Класс - шаблон/описание объекта.
Объект - конкретный экземпляр класса.


2) Основные принципы ООП

Абстракция - выделяем важное поведение и скрываем несущественные детали.

Идея: снаружи важно, что объект умеет делать, а не как именно он это делает.

```ruby
class Payment
  def pay(amount)
    raise NotImplementedError
  end
end

class CardPayment < Payment
  def pay(amount)
    "Paid #{amount} by card"
  end
end

class CashPayment < Payment
  def pay(amount)
    "Paid #{amount} by cash"
  end
end
```

Клиентскому коду не важно, как устроена оплата картой или наличными.
Ему важно, что у объекта есть метод `pay`.


Инкапсуляция - объект сам управляет своими данными и не даёт внешнему коду ломать внутреннее состояние напрямую.

```ruby
class BankAccount
  def initialize(balance)
    @balance = balance
  end

  def withdraw(amount)
    raise "Not enough money" if amount > @balance

    @balance -= amount
  end

  def balance
    @balance
  end
end
```

Плохо:

```ruby
class BankAccount
  attr_accessor :balance
end

account.balance = -100
```

Лучше:

```ruby
account.withdraw(100)
```

Смысл: менять состояние нужно через методы, где можно проверить правила.


Наследование - один класс может переиспользовать и расширять поведение другого класса.

```ruby
class Animal
  def breathe
    "breathing"
  end
end

class Dog < Animal
  def speak
    "woof"
  end
end

dog = Dog.new
dog.breathe
dog.speak
```

`Dog` наследует поведение `Animal`.

Важно: наследование стоит использовать, когда есть отношение "is a":

- Dog is an Animal
- Admin is a User

Если отношение скорее "has a", чаще лучше композиция:

- User has a Profile
- Order has a Payment


Полиморфизм - разные объекты могут отвечать на один и тот же метод по-разному.

```ruby
class PdfReport
  def export
    "export as PDF"
  end
end

class CsvReport
  def export
    "export as CSV"
  end
end

reports = [PdfReport.new, CsvReport.new]

reports.each do |report|
  report.export
end
```

Коду не важно, какой конкретно объект внутри.
Главное, что он отвечает на метод `export`.

В Ruby это часто называют duck typing:

```ruby
def print_report(report)
  report.export
end
```

Если объект ведёт себя как report и имеет метод `export`, его можно использовать.


3) Композиция

Композиция - объект использует другой объект внутри себя.

```ruby
class EmailSender
  def send_email(text)
    "Send email: #{text}"
  end
end

class Notification
  def initialize(sender)
    @sender = sender
  end

  def deliver(text)
    @sender.send_email(text)
  end
end

sender = EmailSender.new
notification = Notification.new(sender)
notification.deliver("Hello")
```

Композиция часто гибче наследования, потому что поведение можно подменять через зависимости.


4) Коротко для интервью

- Абстракция - показываем важный интерфейс, скрываем детали реализации
- Инкапсуляция - защищаем внутреннее состояние объекта
- Наследование - переиспользуем поведение через иерархию классов
- Полиморфизм - один интерфейс, разные реализации
- Композиция - объект строится из других объектов; часто лучше наследования

Пример ответа:

ООП - это подход, где система моделируется через объекты, которые объединяют состояние и поведение. Основные принципы: абстракция, инкапсуляция, наследование и полиморфизм. В Ruby полиморфизм часто реализуется через duck typing: если объект отвечает на нужный метод, его можно использовать независимо от конкретного класса.
