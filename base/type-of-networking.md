1) Что такое OSI model

OSI model - это модель из 7 уровней, которая описывает, как данные проходят по сети.

Она нужна как ментальная карта:

```text
7. Application
6. Presentation
5. Session
4. Transport
3. Network
2. Data Link
1. Physical
```

На практике чаще используют TCP/IP stack, но OSI удобна для объяснения и диагностики.

Пример:

```text
Открываем https://example.com

Application  -> HTTP
Presentation -> TLS/encoding
Transport    -> TCP
Network      -> IP
Data Link    -> Ethernet/Wi-Fi
Physical     -> кабель/радиосигнал
```


2) Layer 1 - Physical

Physical layer - физическая передача битов.

Примеры:

- кабель
- оптика
- радиосигнал Wi-Fi
- электрические сигналы
- разъёмы

Что может сломаться:

- кабель не подключен
- плохой сигнал
- порт выключен
- проблема с железом

На этом уровне не думают про IP, TCP или HTTP.
Тут только передача 0 и 1.


3) Layer 2 - Data Link

Data Link layer - передача кадров внутри локальной сети.

Главные понятия:

- MAC address
- Ethernet frame
- Wi-Fi frame
- switch
- VLAN
- ARP

Пример:

```text
Компьютер хочет отправить пакет на gateway в локальной сети.
Ему нужно знать MAC address gateway.
Для этого используется ARP.
```

Команды:

```bash
ip link
ip neigh
arp -a
```

Что может сломаться:

- неправильный VLAN
- конфликт MAC
- ARP-проблемы
- switch не видит устройство


4) Layer 3 - Network

Network layer - маршрутизация между сетями.

Главные понятия:

- IP address
- subnet
- gateway
- routing
- ICMP
- router

Примеры протоколов:

- IPv4
- IPv6
- ICMP

Пример:

```text
Пакет идёт от 192.168.1.10 к 8.8.8.8.
Если адрес не в локальной сети, пакет отправляется на default gateway.
```

Команды:

```bash
ip addr
ip route
ping 8.8.8.8
traceroute example.com
```

Что может сломаться:

- нет IP-адреса
- неправильная subnet mask
- неправильный gateway
- маршрута нет
- firewall блокирует ICMP/traffic


5) Layer 4 - Transport

Transport layer отвечает за доставку данных между процессами на разных машинах.

Главные протоколы:

- TCP
- UDP

TCP:

- connection-oriented
- есть handshake
- гарантирует доставку и порядок байтов
- используется для HTTP/HTTPS, PostgreSQL, SSH

UDP:

- connectionless
- быстрее и проще
- не гарантирует доставку
- используется для DNS, VoIP, видео, игр

TCP handshake:

```text
Client -> SYN
Server -> SYN-ACK
Client -> ACK
```

Порты:

```text
HTTP  - 80
HTTPS - 443
SSH   - 22
DNS   - 53
PostgreSQL - 5432
Redis - 6379
```

Команды:

```bash
ss -tulpn
nc -vz localhost 5432
curl -v https://example.com
```

Что может сломаться:

- порт закрыт
- firewall блокирует порт
- service не слушает порт
- TCP connection timeout
- connection refused


6) Layer 5 - Session

Session layer отвечает за управление сессией/диалогом между приложениями.

В реальной web-разработке этот слой часто смешан с application layer.

Примеры:

- установка и поддержание сессии
- reconnect
- long-lived connection
- RPC session
- WebSocket connection

В Rails слово session чаще означает application-level session:

```text
cookie/session id/current_user
```

Это не совсем то же самое, что OSI Session layer, но идея похожая: есть состояние общения между клиентом и сервером.


7) Layer 6 - Presentation

Presentation layer отвечает за формат данных, кодирование, сжатие и шифрование.

Примеры:

- TLS/SSL
- JSON
- XML
- protobuf
- gzip
- UTF-8

Для HTTPS:

```text
HTTP работает поверх TLS.
TLS шифрует данные между клиентом и сервером.
```

Что может сломаться:

- истёк TLS-сертификат
- неправильный hostname в сертификате
- клиент и сервер не договорились о TLS version/cipher
- проблемы с encoding
- неправильный формат JSON/XML

Команды:

```bash
openssl s_client -connect example.com:443 -servername example.com
curl -v https://example.com
```


8) Layer 7 - Application

Application layer - уровень прикладных протоколов.

Примеры:

- HTTP
- HTTPS
- DNS
- SMTP
- FTP
- SSH
- WebSocket
- gRPC

Для web-разработчика это самый видимый уровень.

Пример HTTP-запроса:

```http
GET /users/1 HTTP/1.1
Host: example.com
```

Пример ответа:

```http
HTTP/1.1 200 OK
Content-Type: application/json

{"id":1,"name":"Alice"}
```

Что может сломаться:

- неправильный URL
- неправильный HTTP method
- ошибка авторизации
- `404`, `500`, `502`, `503`
- плохой JSON
- API вернул unexpected response

Команды:

```bash
curl -I https://example.com
curl -v https://example.com/api/users/1
dig example.com
```


9) HTTP responses и status codes

HTTP response состоит из:

- status line
- headers
- body

Пример:

```http
HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: no-cache

{"id":1,"name":"Alice"}
```

Группы HTTP-статусов:

- `1xx` - informational, промежуточная информация
- `2xx` - success, запрос успешно обработан
- `3xx` - redirect, нужно перейти по другому адресу
- `4xx` - client error, ошибка на стороне клиента/запроса
- `5xx` - server error, ошибка на стороне сервера

Частые статусы:

```text
200 OK - успешный ответ
201 Created - ресурс создан
204 No Content - успешно, но body нет

301 Moved Permanently - постоянный redirect
302 Found - временный redirect
304 Not Modified - ресурс не изменился, можно использовать кеш

400 Bad Request - плохой запрос
401 Unauthorized - не аутентифицирован
403 Forbidden - нет прав
404 Not Found - ресурс не найден
405 Method Not Allowed - HTTP method не разрешён
409 Conflict - конфликт состояния
422 Unprocessable Entity - данные понятны, но не проходят validation
429 Too Many Requests - rate limit

500 Internal Server Error - ошибка приложения/сервера
502 Bad Gateway - proxy получил плохой ответ от upstream
503 Service Unavailable - сервис недоступен
504 Gateway Timeout - proxy не дождался upstream
```

Разница `401` и `403`:

```text
401 - я не знаю, кто ты. Нужно залогиниться/передать token.
403 - я знаю, кто ты, но тебе нельзя.
```

Разница `400` и `422`:

```text
400 - запрос плохо сформирован.
422 - запрос синтаксически нормальный, но бизнес-валидация не прошла.
```

Команды:

```bash
curl -I https://example.com
curl -v https://example.com
```


10) TLS / SSL / HTTPS

TLS (Transport Layer Security) - протокол шифрования соединения.

SSL - старое название/предшественник TLS.
В разговоре часто говорят "SSL-сертификат", но технически обычно используется TLS.

HTTPS - это HTTP поверх TLS.

```text
HTTP + TLS = HTTPS
```

TLS даёт:

- encryption - трафик зашифрован
- authentication - клиент проверяет, что сервер действительно владеет доменом
- integrity - данные нельзя незаметно изменить по пути

Упрощённый TLS handshake:

```text
1. ClientHello - клиент предлагает TLS versions/ciphers, отправляет SNI
2. ServerHello - сервер выбирает параметры
3. Server отправляет certificate
4. Client проверяет certificate chain, hostname и срок действия
5. Стороны договариваются о session keys
6. Дальше HTTP идёт уже внутри зашифрованного канала
```

Certificate chain:

```text
Server certificate
  -> Intermediate CA
  -> Root CA
```

Что проверяет клиент:

- сертификат не истёк
- домен совпадает с `CN`/`SAN`
- цепочка доверия ведёт к trusted root CA
- сертификат не отозван

SNI (Server Name Indication) - hostname, который клиент отправляет в TLS handshake.

Зачем нужен SNI:

```text
На одном IP может жить много HTTPS-сайтов.
Серверу нужно понять, какой сертификат показать.
```

Что может сломаться:

- certificate expired
- hostname mismatch
- self-signed certificate
- missing intermediate certificate
- старые TLS versions/ciphers
- proxy/load balancer неправильно настроил TLS termination

Команды:

```bash
curl -v https://example.com
openssl s_client -connect example.com:443 -servername example.com
```

TLS termination:

```text
Client -> HTTPS -> Load balancer / Traefik / Nginx
Proxy  -> HTTP or HTTPS -> application
```

То есть TLS может завершаться не в приложении, а на reverse proxy/load balancer.


11) TCP/IP model

В реальной жизни часто говорят не про OSI, а про TCP/IP model.

Примерное соответствие:

| TCP/IP | OSI |
|--------|-----|
| Application | 7 Application, 6 Presentation, 5 Session |
| Transport | 4 Transport |
| Internet | 3 Network |
| Link | 2 Data Link, 1 Physical |

То есть OSI более детальная учебная модель, а TCP/IP ближе к реальному стеку интернета.


12) DNS

DNS часто относят к application layer.

Он переводит domain name в IP address.

Пример:

```text
example.com -> 93.184.216.34
```

Команды:

```bash
dig example.com
nslookup example.com
host example.com
```

Что важно:

- DNS имеет TTL
- результат может кешироваться
- разные DNS-серверы могут временно отдавать разные ответы
- проблема может быть не в приложении, а в DNS


13) Что происходит при открытии сайта

Упрощённо:

```text
1. Браузер смотрит DNS: какой IP у домена?
2. Открывает TCP connection к IP:443.
3. Делает TLS handshake.
4. Отправляет HTTP request.
5. Сервер обрабатывает запрос.
6. Возвращает HTTP response.
7. Браузер парсит HTML/CSS/JS и делает дополнительные запросы.
```

По OSI:

```text
DNS/HTTP - Application
TLS - Presentation
TCP - Transport
IP - Network
Ethernet/Wi-Fi - Data Link
Cable/radio - Physical
```


14) Типичные ошибки и уровни

`DNS_PROBE_FINISHED_NXDOMAIN`

```text
Проблема с DNS/application layer.
Домен не резолвится.
```

`Connection refused`

```text
IP доступен, но порт закрыт или service не слушает.
Чаще transport/application.
```

`Connection timeout`

```text
Пакеты не доходят или блокируются.
Может быть network/firewall/routing.
```

`SSL certificate expired`

```text
Проблема TLS/presentation layer.
```

`502 Bad Gateway`

```text
Proxy/load balancer не смог получить нормальный ответ от upstream.
Часто application/reverse proxy layer.
```

`503 Service Unavailable`

```text
Сервис недоступен, перегружен или выключен.
```


15) Полезные команды для диагностики

DNS:

```bash
dig example.com
nslookup example.com
```

IP/routes:

```bash
ip addr
ip route
ping 8.8.8.8
traceroute example.com
```

Ports/connections:

```bash
ss -tulpn
nc -vz example.com 443
```

HTTP/TLS:

```bash
curl -I https://example.com
curl -v https://example.com
openssl s_client -connect example.com:443 -servername example.com
```

Logs:

```bash
journalctl -u nginx -f
docker logs container_name
tail -f production.log
```


16) Виды портов

Port - число, которое помогает доставить сетевой трафик нужному процессу на машине.

IP отвечает на вопрос:

```text
На какую машину отправить пакет?
```

Port отвечает на вопрос:

```text
В какой процесс/сервис на этой машине отдать данные?
```

Пример:

```text
93.184.216.34:443
```

`93.184.216.34` - IP-адрес сервера.
`443` - порт HTTPS.


Диапазоны портов:

- `0-1023` - well-known ports, системные/стандартные порты
- `1024-49151` - registered ports, зарегистрированные порты приложений
- `49152-65535` - dynamic/private/ephemeral ports, временные клиентские порты

Well-known examples:

```text
20/21 - FTP
22    - SSH
25    - SMTP
53    - DNS
80    - HTTP
110   - POP3
143   - IMAP
443   - HTTPS
```

Registered examples:

```text
3000 - Rails dev server
3306 - MySQL
5432 - PostgreSQL
6379 - Redis
8080 - alternative HTTP/dev server
```

Ephemeral ports:

```text
Client -> Server
54321  -> 443
```

Когда браузер подключается к `example.com:443`, на стороне клиента обычно используется случайный временный source port.

Пример:

```text
client 192.168.1.10:54321 -> server 93.184.216.34:443
```


TCP ports и UDP ports - это разные пространства.

Один и тот же номер может использоваться и в TCP, и в UDP:

```text
DNS: UDP 53 и TCP 53
HTTP: обычно TCP 80
HTTPS: обычно TCP 443, но HTTP/3 использует UDP 443
```

Listening port - порт, на котором процесс ждёт входящие соединения.

```bash
ss -tulpn
```

Пример:

```text
nginx слушает 0.0.0.0:80
postgres слушает 127.0.0.1:5432
```

Source port - временный порт клиента.
Destination port - порт сервиса, к которому клиент подключается.

Что может сломаться:

- сервис не слушает порт
- порт слушает только `127.0.0.1`, а нужен доступ извне
- firewall блокирует порт
- Docker port не проброшен наружу
- другой процесс уже занял порт

Команды:

```bash
ss -tulpn
nc -vz localhost 5432
curl -v http://localhost:3000
```


17) Cloudflare и РКН по уровням OSI

Cloudflare - не один конкретный уровень, а набор сервисов на разных уровнях.

Примеры:

- DNS - application layer, потому что Cloudflare может быть DNS-провайдером
- CDN / reverse proxy - application layer, HTTP/HTTPS
- WAF - application layer, фильтрация HTTP-запросов
- TLS termination - presentation/application layer, работа с HTTPS-сертификатами
- DDoS protection L3/L4 - network/transport layer, защита от IP/TCP/UDP атак
- DDoS protection L7 - application layer, защита от HTTP flood
- Load balancing - чаще application/transport layer, зависит от режима

Пример обычного flow с Cloudflare:

```text
Browser
  -> DNS возвращает Cloudflare IP
  -> Browser подключается к Cloudflare
  -> Cloudflare принимает HTTPS
  -> Cloudflare проксирует запрос к origin server
```

То есть для обычного сайта Cloudflare чаще всего виден как:

```text
DNS + CDN/reverse proxy + TLS + WAF
```

РКН/провайдерские блокировки тоже могут работать на разных уровнях.

Возможные варианты:

- DNS blocking - домен не резолвится или резолвится неправильно
- IP blocking - блокируется IP-адрес, network layer
- SNI blocking - смотрят hostname в TLS ClientHello, presentation/application boundary
- HTTP Host/URL blocking - фильтрация по HTTP-заголовку `Host` или URL, application layer
- DPI - deep packet inspection, анализ трафика на нескольких уровнях

Примеры:

```text
Блокировка по IP      -> Network layer
Блокировка по TCP port -> Transport layer
Блокировка по DNS     -> Application layer
Блокировка по HTTP URL -> Application layer
Блокировка по SNI     -> TLS/Presentation layer
```

Важно: на практике такие системы часто комбинируют несколько подходов, поэтому нельзя сказать "Cloudflare работает только на L7" или "РКН работает только на L3".


18) Коротко для интервью

- OSI model - учебная модель из 7 уровней сети
- Physical - кабель/радиосигнал/биты
- Data Link - MAC, Ethernet, Wi-Fi, switch, ARP
- Network - IP, routing, gateway, ICMP
- Transport - TCP/UDP, ports, delivery between processes
- Session - управление сессией/соединением
- Presentation - encoding, compression, TLS, форматы данных
- Application - HTTP, DNS, SSH, SMTP, gRPC
- TCP надёжен и гарантирует порядок, UDP быстрее, но без гарантий доставки
- DNS переводит доменное имя в IP
- HTTPS обычно значит HTTP поверх TLS поверх TCP поверх IP
- HTTP status codes: `2xx` успех, `3xx` redirect, `4xx` ошибка клиента, `5xx` ошибка сервера
- TLS шифрует соединение, проверяет сертификат сервера и защищает целостность данных
- SSL - старое название, на практике обычно используют TLS
- SNI помогает серверу выбрать сертификат для нужного hostname
- Port определяет конкретный процесс/сервис на машине
- Well-known ports - `0-1023`, registered - `1024-49151`, ephemeral - `49152-65535`
- TCP и UDP порты - разные пространства, например DNS может работать на UDP 53 и TCP 53
- Cloudflare обычно работает как DNS/CDN/reverse proxy/WAF, то есть часто L7, но DDoS-защита может быть L3/L4
- Блокировки провайдера/РКН могут быть на DNS, IP, TCP/TLS/SNI и HTTP уровнях

Пример ответа:

OSI model - это модель из 7 уровней, которая помогает понимать, где именно находится сетевая проблема. Снизу идут physical и data link: кабель, Wi-Fi, MAC, Ethernet. Потом network layer: IP и routing. Потом transport layer: TCP/UDP и порты. Выше session/presentation: сессии, TLS, encoding, форматы данных. На application layer находятся HTTP, DNS, SSH, gRPC. Например, когда мы открываем HTTPS-сайт, сначала работает DNS, потом TCP connection на 443 порт, затем TLS handshake, потом HTTP-запрос. На практике часто говорят ещё про TCP/IP model, где верхние уровни OSI объединены в application layer.
