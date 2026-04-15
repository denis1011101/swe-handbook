1) Docker

Docker - инструмент для запуска приложений в контейнерах.

Контейнер - изолированный процесс с собственным filesystem, зависимостями, env-переменными и сетевыми настройками.

Главная идея:

```text
Собираем приложение в image.
Запускаем image как container.
```

Image - шаблон приложения.
Container - запущенный экземпляр image.

Пример Dockerfile:

```dockerfile
FROM ruby:3.3

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

CMD ["ruby", "app.rb"]
```

Типичные команды:

```bash
docker build -t my-app .
docker run --rm my-app
docker ps
docker ps -a
docker logs container_name
docker exec -it container_name bash
docker stop container_name
```

Что важно понимать:

- контейнеры должны быть stateless, состояние лучше хранить во внешней БД/volume/object storage
- image должен быть воспроизводимым
- env-переменные удобны для конфигурации
- один контейнер обычно запускает один основной процесс


2) Linux primitives под контейнерами

Контейнеры - это не магия Docker.
В Linux уже есть механизмы, из которых можно собрать изоляцию примерно как в контейнере.

Основные building blocks:

- namespaces - изолируют то, что процесс "видит"
- cgroups - ограничивают ресурсы
- root filesystem / chroot / pivot_root - дают свой filesystem
- capabilities - ограничивают root-права
- seccomp - ограничивает системные вызовы
- mounts - управляют видимостью файловых систем
- virtual network interfaces / bridge / iptables - дают сетевую изоляцию

Namespaces:

```text
PID namespace     - процесс видит свой список процессов
NET namespace     - свои network interfaces, routes, ports
MNT namespace     - свои mount points
UTS namespace     - свой hostname
IPC namespace     - свои IPC resources
USER namespace    - свои user/group ids
CGROUP namespace  - своё представление cgroups
```

Пример идеи:

```text
Без PID namespace процесс видит все процессы хоста.
С PID namespace процесс может думать, что он PID 1 внутри контейнера.
```

Cgroups:

```text
Ограничивают CPU, memory, IO, pids.
```

Например Docker options:

```bash
docker run --memory=512m --cpus=1 my-app
```

Capabilities:

```text
Linux root-права разбиты на отдельные capabilities.
Контейнеру можно дать не все root-возможности.
```

Пример:

```bash
docker run --cap-drop=ALL --cap-add=NET_BIND_SERVICE my-app
```

Seccomp:

```text
Фильтр системных вызовов.
Можно запретить опасные syscalls.
```

Root filesystem:

```text
Процессу можно дать отдельный rootfs, чтобы он видел свой /bin, /lib, /app.
```

Сеть:

```text
Контейнер обычно получает virtual network interface.
Она подключается к bridge на хосте.
NAT/iptables помогают выпускать трафик наружу и пробрасывать порты.
```

Очень грубо контейнер можно представить так:

```text
process
  + namespaces
  + cgroups
  + rootfs
  + capabilities/seccomp
  + virtual network
```

Docker удобен тем, что собирает эти Linux-механизмы в простой workflow:

```text
Dockerfile -> image -> container
```

На интервью:

```text
Контейнер - это изолированный Linux-процесс, а не маленькая виртуальная машина.
Изоляция строится на namespaces, ограничения ресурсов - на cgroups, filesystem приходит из image/rootfs.
```


3) Docker Compose

Docker Compose используют для локального запуска нескольких сервисов.

Например:

- Rails-приложение
- PostgreSQL
- Redis
- Sidekiq

Пример `docker-compose.yml`:

```yaml
services:
  web:
    build: .
    command: bundle exec rails server -b 0.0.0.0
    ports:
      - "3000:3000"
    depends_on:
      - db
      - redis
    environment:
      DATABASE_URL: postgres://postgres:postgres@db:5432/app_development
      REDIS_URL: redis://redis:6379/0

  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: postgres
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7

volumes:
  postgres_data:
```

Типичные команды:

```bash
docker compose up
docker compose up -d
docker compose down
docker compose logs -f web
docker compose exec web bash
docker compose run --rm web rails db:migrate
```

Compose - это удобно для dev/staging, но не полноценный orchestrator для большого production.


4) Docker volumes и networks

Volume - способ хранить данные вне жизненного цикла контейнера.

Пример:

```bash
docker volume ls
docker volume inspect postgres_data
```

Если удалить контейнер PostgreSQL без volume, данные могут пропасть.
Если данные лежат в volume, новый контейнер может использовать их снова.

Network - сеть между контейнерами.

В Compose сервисы видят друг друга по имени:

```text
web -> db:5432
web -> redis:6379
```

То есть приложение ходит не на `localhost`, а на имя сервиса внутри docker network.


5) GlusterFS

GlusterFS - распределённая файловая система.

Она позволяет объединить диски/директории на нескольких серверах в одно общее хранилище.

Главная идея:

```text
Несколько серверов дают свои директории.
GlusterFS собирает их в один volume.
Клиенты монтируют этот volume как обычную файловую систему.
```

Основные понятия:

- node / peer - сервер в GlusterFS-кластере
- brick - директория на сервере, из которой строится хранилище
- volume - логическое хранилище из bricks
- replica - копирование данных на несколько bricks
- distributed volume - данные распределяются по bricks
- replicated volume - данные дублируются для отказоустойчивости
- dispersed volume - похоже на erasure coding, экономит место по сравнению с полной репликацией

Пример:

```text
server1:/data/brick1
server2:/data/brick1

-> replicated volume
-> файл хранится на двух серверах
```

Типичные команды:

```bash
gluster peer probe server2
gluster peer status
gluster volume create gv0 replica 2 server1:/data/brick1 server2:/data/brick1
gluster volume start gv0
gluster volume info
gluster volume status
```

Монтирование:

```bash
mount -t glusterfs server1:/gv0 /mnt/gv0
```

Когда полезен:

- нужно общее файловое хранилище на нескольких серверах
- нужно хранить uploads/media/shared files
- нужно пережить падение одной ноды при replicated volume
- хочется distributed storage без отдельного SAN/NAS

Плюсы:

- horizontal scaling за счёт добавления bricks/nodes
- можно сделать replication
- клиент видит обычную файловую систему
- open source

Минусы:

- сложнее обычного local disk
- нужно следить за split-brain
- latency выше, чем у локального диска
- много мелких файлов могут быть проблемой
- нужно аккуратно планировать replication, healing и monitoring

Split-brain - ситуация, когда replicas разошлись и GlusterFS не может автоматически понять, какая версия файла правильная.

Healing - процесс синхронизации replicas после сбоя.

Команды для диагностики:

```bash
gluster volume heal gv0 info
gluster volume heal gv0 info split-brain
gluster volume status
gluster peer status
```

Как связано с Docker/Kubernetes:

```text
Контейнеры обычно stateless.
Если нужно общее persistent storage, можно использовать внешнее хранилище.
GlusterFS - один из вариантов такого хранилища.
```

В Kubernetes persistent storage обычно подключают через PV/PVC и storage class.
В новых production-инсталляциях чаще встречаются managed storage, Ceph, cloud disks, NFS или CSI-драйверы, но GlusterFS важно знать как пример distributed filesystem.


6) Docker Swarm

Docker Swarm - встроенный orchestrator Docker для запуска контейнеров на нескольких серверах.

Основные понятия:

- node - сервер в кластере
- manager node - управляет кластером
- worker node - запускает задачи
- service - описание того, что нужно запустить
- task - конкретный запущенный container внутри service
- stack - набор services из compose-like файла

Инициализация:

```bash
docker swarm init
```

Создать service:

```bash
docker service create --name web --replicas 3 -p 80:3000 my-app
```

Посмотреть services:

```bash
docker service ls
docker service ps web
```

Обновить image:

```bash
docker service update --image my-app:v2 web
```

Запустить stack:

```bash
docker stack deploy -c docker-compose.yml app
docker stack services app
docker stack ps app
docker stack rm app
```

Что даёт Swarm:

- replicas
- rolling updates
- service discovery
- overlay network между нодами
- restart containers при падении
- secrets/configs

Когда подходит:

- небольшой/средний кластер
- хочется проще, чем Kubernetes
- команда уже живёт в Docker ecosystem

Ограничение: Kubernetes популярнее и богаче по ecosystem, но Swarm проще для понимания и эксплуатации.


7) Kubernetes

Kubernetes (k8s) - orchestrator для контейнеров.

Он управляет запуском, масштабированием, сетью, конфигурацией и восстановлением контейнеров в кластере.

Основные понятия:

- cluster - набор машин, на которых работает Kubernetes
- node - машина в кластере
- control plane - управляет кластером
- worker node - запускает приложения
- pod - минимальная единица запуска, обычно один или несколько контейнеров
- deployment - описывает желаемое состояние pod'ов и replicas
- service - стабильная сеть/адрес для доступа к pod'ам
- ingress - HTTP/HTTPS вход в кластер
- configmap - конфигурация
- secret - секреты
- namespace - логическое разделение ресурсов

Пример deployment:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: my-app:1.0.0
          ports:
            - containerPort: 3000
```

Пример service:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 3000
```

Типичные команды:

```bash
kubectl get nodes
kubectl get pods
kubectl get deployments
kubectl get services
kubectl describe pod pod_name
kubectl logs pod_name
kubectl exec -it pod_name -- bash
kubectl apply -f deployment.yml
kubectl delete -f deployment.yml
```

Что даёт Kubernetes:

- replicas
- rolling updates
- self-healing
- service discovery
- secrets/configmaps
- namespaces
- horizontal scaling
- ingress
- богатую ecosystem

Kubernetes vs Docker Swarm:

- Swarm проще и ближе к Docker CLI
- Kubernetes сложнее, но мощнее и популярнее в production
- Kubernetes имеет больше инструментов вокруг: Helm, Ingress controllers, operators, managed clusters


8) Minikube

Minikube - локальный Kubernetes-кластер для разработки и обучения.

Обычно запускает single-node cluster на локальной машине.

Зачем нужен:

- потрогать Kubernetes локально
- проверить deployment/service/ingress
- учиться `kubectl`
- тестировать манифесты до production

Типичные команды:

```bash
minikube start
minikube status
minikube dashboard
minikube stop
minikube delete
```

Работа с `kubectl`:

```bash
kubectl get pods
kubectl apply -f deployment.yml
kubectl port-forward service/web 3000:80
```

Пример доступа к сервису:

```bash
minikube service web
```

Важно: Minikube похож на Kubernetes API, но это не полноценный production-кластер.
Он нужен для локального обучения и проверки.


9) Helm

Helm - package manager для Kubernetes.

Он помогает устанавливать и обновлять приложения в Kubernetes без ручного копирования большого количества YAML.

Главные понятия:

- chart - пакет Kubernetes-манифестов
- values.yaml - параметры chart'а
- template - YAML-шаблон, куда подставляются values
- release - установленный экземпляр chart'а в кластере
- repository - место, где хранятся charts

Простая структура chart:

```text
my-app/
  Chart.yaml
  values.yaml
  templates/
    deployment.yaml
    service.yaml
    ingress.yaml
```

`Chart.yaml` - метаданные chart'а:

```yaml
apiVersion: v2
name: my-app
version: 0.1.0
appVersion: "1.0.0"
```

`values.yaml` - настройки по умолчанию:

```yaml
image:
  repository: my-app
  tag: "1.0.0"

replicaCount: 3

service:
  port: 80
```

Template использует values:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  template:
    spec:
      containers:
        - name: web
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
```

Типичные команды:

```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm install my-redis bitnami/redis
helm list
helm upgrade my-redis bitnami/redis
helm rollback my-redis 1
helm uninstall my-redis
```

Установить свой chart:

```bash
helm install my-app ./my-app
```

Обновить release с новыми values:

```bash
helm upgrade my-app ./my-app -f values.production.yaml
```

Посмотреть, какой YAML получится после шаблонизации:

```bash
helm template my-app ./my-app
```

Проверить без реального применения:

```bash
helm upgrade my-app ./my-app --dry-run --debug
```

Зачем нужен:

- не писать много YAML вручную
- переиспользовать готовые charts
- управлять версиями релизов
- настраивать приложение через `values.yaml`
- делать upgrade/rollback
- иметь один chart для разных окружений: dev/staging/production

Пример разных values:

```text
values.development.yaml
values.staging.yaml
values.production.yaml
```

На интервью:

```text
Helm берёт templates и values, генерирует Kubernetes manifests и устанавливает их в кластер как release.
```


10) Registry

Registry - место, где хранятся Docker images.

Примеры:

- Docker Hub
- GitHub Container Registry
- GitLab Container Registry
- private registry

Типичный flow:

```bash
docker build -t registry.example.com/my-app:1.0.0 .
docker push registry.example.com/my-app:1.0.0
docker pull registry.example.com/my-app:1.0.0
```

В production лучше использовать versioned tags:

```text
my-app:2026-04-16-abc123
```

А не только:

```text
latest
```


11) Consul

Consul - инструмент для service discovery, health checks и key-value конфигурации.

Основные возможности:

- service discovery - сервисы регистрируются и находят друг друга
- health checks - Consul знает, жив сервис или нет
- KV store - хранение конфигурации
- DNS/API для поиска сервисов

Пример идеи:

```text
api-service регистрируется в Consul.
worker-service спрашивает Consul: где сейчас api-service?
Consul возвращает здоровые instances.
```

Типичные команды:

```bash
consul members
consul catalog services
consul health checks
consul kv put app/config/max_workers 5
consul kv get app/config/max_workers
```

Service definition:

```json
{
  "service": {
    "name": "web",
    "port": 3000,
    "check": {
      "http": "http://localhost:3000/health",
      "interval": "10s"
    }
  }
}
```

Когда полезен:

- много сервисов
- динамические адреса
- нужны health checks
- нужна централизованная конфигурация


12) Traefik

Traefik - reverse proxy и load balancer, который хорошо работает с Docker, Swarm, Kubernetes и Consul.

Он принимает HTTP/HTTPS-трафик и маршрутизирует его к нужным сервисам.

Основные задачи:

- reverse proxy
- routing по host/path
- TLS/Let's Encrypt
- load balancing
- auto-discovery сервисов

Пример идеи:

```text
app.example.com -> web service
api.example.com -> api service
```

В Docker/Swarm Traefik часто читает labels:

```yaml
services:
  web:
    image: my-app
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.web.rule=Host(`app.example.com`)"
      - "traefik.http.services.web.loadbalancer.server.port=3000"
```

Почему удобен:

- сам находит контейнеры/services
- не нужно вручную переписывать nginx config при каждом новом сервисе
- умеет автоматически получать TLS-сертификаты

Чем отличается от Nginx в типичном разговоре:

- Nginx часто конфигурируют статически
- Traefik больше заточен под dynamic infrastructure и service discovery

В Kubernetes Traefik может работать как Ingress Controller.


13) Nginx

Nginx - web server, reverse proxy и load balancer.

Часто используется для:

- отдачи статических файлов
- reverse proxy к приложению
- TLS termination
- gzip/compression
- load balancing
- rate limiting
- buffering

Пример reverse proxy к Rails/Puma:

```nginx
server {
  listen 80;
  server_name app.example.com;

  location / {
    proxy_pass http://127.0.0.1:3000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
  }
}
```

Пример load balancing:

```nginx
upstream app_servers {
  server 10.0.0.1:3000;
  server 10.0.0.2:3000;
}

server {
  listen 80;

  location / {
    proxy_pass http://app_servers;
  }
}
```

Типичные команды:

```bash
nginx -t
systemctl status nginx
systemctl reload nginx
systemctl restart nginx
journalctl -u nginx -f
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log
```

Что важно:

- `nginx -t` проверяет конфиг перед reload
- `reload` мягко применяет конфиг без полного restart
- `502 Bad Gateway` часто значит, что upstream недоступен или неправильно настроен
- `X-Forwarded-For` и `X-Forwarded-Proto` важны, когда приложение стоит за proxy

Nginx vs Traefik:

- Nginx чаще конфигурируют статически через config files
- Traefik лучше заточен под dynamic discovery Docker/Kubernetes services
- оба могут быть reverse proxy и load balancer


14) Caddy

Caddy - web server и reverse proxy с простым конфигом и автоматическим HTTPS.

Главная фишка Caddy:

```text
Автоматически получает и обновляет TLS-сертификаты через Let's Encrypt.
```

Пример Caddyfile:

```caddyfile
app.example.com {
  reverse_proxy localhost:3000
}
```

Это уже означает:

- слушать `app.example.com`
- получить TLS-сертификат
- принимать HTTPS
- проксировать запросы на `localhost:3000`

Пример для статических файлов:

```caddyfile
example.com {
  root * /var/www/html
  file_server
}
```

Типичные команды:

```bash
caddy validate --config /etc/caddy/Caddyfile
systemctl status caddy
systemctl reload caddy
journalctl -u caddy -f
```

Когда удобен:

- хочется очень простой reverse proxy
- нужен HTTPS без ручной настройки certbot
- небольшой сервис или pet-project
- быстрый setup для production без сложной dynamic infrastructure

Caddy vs Nginx:

- Caddy проще для HTTPS by default
- Nginx гибче и привычнее в больших legacy/production setup
- Nginx ecosystem больше, но конфигурация обычно более verbose


15) Certbot

Certbot - утилита для получения и обновления TLS-сертификатов Let's Encrypt.

Часто используется вместе с Nginx или Apache.

Главная идея:

```text
Certbot доказывает Let's Encrypt, что ты контролируешь домен.
После этого получает сертификат и настраивает web server.
```

Типичный flow:

```text
1. DNS домена указывает на сервер.
2. На сервере открыт 80/443 порт.
3. Certbot проходит ACME challenge.
4. Let's Encrypt выдаёт certificate.
5. Nginx начинает отдавать HTTPS.
6. Certbot автоматически обновляет certificate до истечения срока.
```

Команда для Nginx:

```bash
certbot --nginx -d example.com -d www.example.com
```

Только получить сертификат без изменения Nginx-конфига:

```bash
certbot certonly --nginx -d example.com
```

Проверить renewal:

```bash
certbot renew --dry-run
```

Посмотреть сертификаты:

```bash
certbot certificates
```

Где обычно лежат сертификаты:

```text
/etc/letsencrypt/live/example.com/fullchain.pem
/etc/letsencrypt/live/example.com/privkey.pem
```

Что важно:

- Let's Encrypt сертификаты обычно живут 90 дней
- renewal должен быть автоматизирован через systemd timer или cron
- для HTTP-01 challenge домен должен быть доступен по 80 порту
- для wildcard certificate обычно нужен DNS-01 challenge
- после renewal web server должен reload'нуть сертификаты

Типичные проблемы:

- DNS ещё не указывает на сервер
- 80 порт закрыт firewall'ом
- Nginx config сломан
- rate limit Let's Encrypt
- certificate expired, потому что renewal не работал

Certbot vs Caddy:

- Certbot отдельно получает/обновляет сертификаты для Nginx/Apache
- Caddy умеет automatic HTTPS сам, без отдельного Certbot
- в Nginx setup Certbot встречается очень часто


16) Виды балансировщиков

Load balancer распределяет трафик между несколькими backend-серверами.

Зачем нужен:

- распределить нагрузку
- повысить отказоустойчивость
- убрать unhealthy instances из ротации
- сделать rolling deploy без простоя
- спрятать несколько backend'ов за одним endpoint

L4 load balancer - работает на transport layer.

Обычно смотрит на:

- IP
- TCP/UDP port
- connection

Пример:

```text
client -> load balancer:443 -> backend1:443 / backend2:443
```

Плюсы L4:

- быстрый
- не обязан понимать HTTP
- подходит для TCP/UDP сервисов

Минусы:

- не маршрутизирует по HTTP path/header
- меньше контекста о запросе


L7 load balancer - работает на application layer.

Обычно понимает HTTP/HTTPS:

- host
- path
- headers
- cookies
- method

Пример:

```text
app.example.com/api -> api service
app.example.com/admin -> admin service
```

Плюсы L7:

- routing по host/path
- TLS termination
- redirects
- sticky sessions по cookie
- rate limiting / WAF logic

Минусы:

- сложнее
- обычно дороже по ресурсам, чем L4


По реализации балансировщики бывают:

- hardware load balancer - отдельное железо
- software load balancer - Nginx, HAProxy, Envoy, Traefik
- cloud load balancer - AWS ELB/ALB/NLB, GCP Load Balancer, Azure Load Balancer
- DNS load balancing - DNS отдаёт разные IP

Примеры:

```text
Nginx  - L7 reverse proxy/load balancer
HAProxy - L4/L7 load balancer
Traefik - L7 reverse proxy/load balancer с dynamic discovery
AWS ALB - L7 load balancer
AWS NLB - L4 load balancer
```

Алгоритмы балансировки:

- round robin - по очереди
- least connections - на backend с меньшим числом соединений
- ip hash - один client IP чаще попадает на один backend
- random - случайный backend
- weighted round robin - backend'ам задают веса

Health checks:

```text
Load balancer периодически проверяет backend.
Если backend unhealthy, трафик на него не отправляется.
```

Sticky sessions:

```text
Один пользователь закрепляется за одним backend'ом.
```

Нужно, если приложение хранит session state локально.
Но лучше хранить sessions во внешнем хранилище, например Redis, чтобы backend'ы были stateless.

Active-passive:

```text
Один сервер active, второй standby.
При падении active трафик переключается на standby.
```

Active-active:

```text
Все backend'ы одновременно принимают трафик.
```

Типичные проблемы:

- backend unhealthy
- health check смотрит не тот endpoint
- sticky sessions маскируют проблемы stateless-архитектуры
- неверные `X-Forwarded-*` headers
- неправильный timeout между proxy и upstream
- TLS termination настроен не там, где ожидали


17) Типичный request flow

Пример production flow:

```text
Browser
  -> DNS
  -> CDN / Load balancer
  -> Traefik / Nginx / Caddy
  -> Docker Swarm service
  -> Rails container
  -> PostgreSQL / Redis / external API
```

Для Kubernetes flow похожий:

```text
Browser
  -> DNS
  -> Load balancer
  -> Ingress Controller / Traefik / Nginx
  -> Kubernetes Service
  -> Pod
  -> PostgreSQL / Redis / external API
```

Consul может участвовать как service discovery/config store:

```text
Service registers in Consul.
Traefik/app discovers healthy service instances.
```

Docker/Swarm отвечает за запуск контейнеров.
Kubernetes отвечает за запуск pod'ов и управление desired state.
Traefik/Nginx/Caddy отвечают за входящий HTTP/HTTPS-трафик.
Consul отвечает за обнаружение сервисов/health/config.


18) Ubuntu/Linux утилиты для диагностики

Файлы и директории:

```bash
ls -lah
pwd
cd /path
tree
find . -name "*.log"
du -sh *
df -h
```

Просмотр файлов:

```bash
cat app.log
less app.log
head -n 50 app.log
tail -n 100 app.log
tail -f app.log
```

Поиск:

```bash
grep "ERROR" app.log
grep -R "database" .
rg "ERROR"
```

Процессы:

```bash
ps aux
top
htop
kill -TERM pid
kill -9 pid
```

`kill -9` лучше использовать только если обычный graceful stop не помог.

Сеть:

```bash
curl -I https://example.com
curl http://localhost:3000/health
ss -tulpn
ping 8.8.8.8
dig example.com
nslookup example.com
traceroute example.com
```

Сервисы systemd:

```bash
systemctl status nginx
systemctl restart nginx
journalctl -u nginx -f
journalctl -xe
```

Права:

```bash
chmod +x script.sh
chown user:user file.txt
ls -l
```

Архивы:

```bash
tar -czf archive.tar.gz folder
tar -xzf archive.tar.gz
zip -r archive.zip folder
unzip archive.zip
```

Пакеты:

```bash
apt update
apt install package_name
apt remove package_name
dpkg -l
```

На сервере эти команды обычно запускают через `sudo`.


19) Типичные проблемы и куда смотреть

Приложение не отвечает:

- `docker ps`
- `docker logs`
- `curl /health`
- `ss -tulpn`
- Traefik/Nginx/Caddy logs
- application logs

Контейнер постоянно рестартится:

- `docker logs container`
- проверить env-переменные
- проверить доступность БД/Redis
- проверить command/entrypoint

Не работает сеть между контейнерами:

- проверить docker network
- использовать имя сервиса, а не `localhost`
- проверить ports и expose

Не работает DNS:

- `dig domain`
- `nslookup domain`
- проверить DNS records
- проверить Traefik router rule / host

Не хватает места:

- `df -h`
- `du -sh *`
- `docker system df`
- осторожно с `docker system prune`, он может удалить неиспользуемые containers/images/networks/cache

Высокая нагрузка:

- `top` / `htop`
- `docker stats`
- database slow queries
- application metrics
- logs и APM

Kubernetes pod не стартует:

- `kubectl get pods`
- `kubectl describe pod pod_name`
- `kubectl logs pod_name`
- проверить image/tag
- проверить env/configmap/secret
- проверить readiness/liveness probes

GlusterFS проблемы:

- `gluster peer status`
- `gluster volume status`
- `gluster volume heal gv0 info`
- проверить split-brain
- проверить mount на клиенте
- проверить сеть между нодами

Certbot/HTTPS проблемы:

- `certbot certificates`
- `certbot renew --dry-run`
- проверить DNS A/AAAA records
- проверить доступность 80/443 портов
- `nginx -t`
- `systemctl status certbot.timer`

Load balancer проблемы:

- проверить health checks
- проверить upstream/backend status
- проверить access/error logs
- проверить timeouts
- проверить `X-Forwarded-For` / `X-Forwarded-Proto`
- проверить TLS termination


20) Коротко для интервью

- Docker - запускает приложение в контейнерах
- Image - шаблон, container - запущенный экземпляр image
- Dockerfile - инструкция сборки image
- Контейнер - это изолированный Linux-процесс, а не полноценная виртуальная машина
- Namespaces изолируют процессы, сеть, mounts, hostname и другие ресурсы
- Cgroups ограничивают CPU, memory, IO и количество процессов
- Docker Compose - локальный запуск нескольких сервисов
- Volume - хранение данных вне контейнера
- Network - сеть между контейнерами
- GlusterFS - распределённая файловая система для общего storage на нескольких серверах
- Brick - директория на node, из bricks строится GlusterFS volume
- Replicated volume - хранит копии данных на нескольких bricks для отказоустойчивости
- Split-brain - конфликт replicas, когда непонятно, какая версия файла правильная
- Docker Swarm - orchestrator Docker для запуска services на нескольких node
- Service в Swarm - желаемое состояние приложения, например 3 replicas
- Stack - набор services, похожий на compose-файл
- Kubernetes - orchestrator для контейнеров, управляет pod'ами, deployments, services и desired state
- Pod - минимальная единица запуска в Kubernetes
- Deployment - управляет replicas и rolling updates
- Service в Kubernetes - стабильный доступ к pod'ам
- Ingress - HTTP/HTTPS вход в кластер
- Minikube - локальный single-node Kubernetes для обучения и тестов
- Helm - package manager для Kubernetes
- Registry - хранилище Docker images
- Consul - service discovery, health checks, KV config
- Traefik - reverse proxy/load balancer с dynamic discovery и TLS
- Nginx - web server/reverse proxy/load balancer, часто со статическим конфигом
- Caddy - web server/reverse proxy с простым конфигом и automatic HTTPS
- Certbot - утилита для получения и обновления Let's Encrypt TLS-сертификатов
- L4 load balancer - балансирует по IP/port/TCP/UDP, не понимает HTTP
- L7 load balancer - понимает HTTP host/path/headers/cookies
- Health check - проверяет, жив ли backend
- Sticky sessions - закрепляют пользователя за одним backend'ом
- Ubuntu утилиты - `curl`, `grep`, `tail`, `ps`, `top`, `ss`, `dig`, `systemctl`, `journalctl`, `df`, `du`

Пример ответа:

Docker нужен, чтобы упаковать приложение и зависимости в image и запускать его как контейнер. Для локальной разработки часто используют Docker Compose, где вместе поднимают app, PostgreSQL, Redis и workers. Контейнеры обычно stateless, а для persistent/shared storage можно использовать volumes или внешние хранилища; GlusterFS - пример распределённой файловой системы, где несколько серверов дают bricks, а клиенты монтируют общий volume. Docker Swarm - более простой orchestrator, который запускает services на нескольких нодах. Kubernetes - более мощный и популярный orchestrator: он управляет pod'ами, deployments, services, ingress, configmaps и secrets. Minikube используют, чтобы локально поднять single-node Kubernetes для обучения и проверки манифестов. На входе обычно стоит reverse proxy/load balancer: Traefik удобен для dynamic discovery, Nginx классический и гибкий, Caddy прост и умеет automatic HTTPS. Балансировщики бывают L4, которые работают на уровне TCP/UDP, и L7, которые понимают HTTP host/path/headers; health checks помогают убирать unhealthy backend'ы из ротации. В Nginx setup для Let's Encrypt часто используют Certbot, который получает и обновляет TLS-сертификаты. Consul используют для service discovery, health checks и key-value конфигурации. Для диагностики на Ubuntu важно уверенно пользоваться `curl`, `tail`, `grep`, `ps`, `top`, `ss`, `dig`, `systemctl`, `journalctl`, `df` и `du`.
