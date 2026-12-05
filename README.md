# Жекелендірілген туристік ұсыныстарды іріктеу модулі бар туристік фирманы басқарудың веб-жүйесі

Автор: Азаматкызы Аянат, BKTZh 3229-8

## Мәселе

Туристік фирмалар клиентке тур таңдауды көбіне қолмен жасайды, бұл көп уақыт алады және клиенттің қалауын толық ескермейді. Жүйе клиенттің параметрлері (ел, бюджет, күн саны) бойынша қолжетімді турларды автоматты түрде іріктеп, ыңғайлы тапсырыс беруге мүмкіндік береді. Жүйе туристік фирманың клиенттеріне және менеджерлеріне керек.

## Акторлар

- Клиент
- Менеджер
- Әкімші

## Талаптар

### Функционалдық

1. Жүйе клиенттің параметрлері бойынша турларды іріктеуі керек
2. Жүйе тапсырысты сақтауы керек

### Функционалдық емес

1. Жүйе веб-браузерде жұмыс істеуі керек

## Диаграммалар

### 1. Use Case

![Use Case](diagrams/01-usecase.png)

### 2. Class

![Class](diagrams/02-class.png)

### 3. Activity: Жекелендірілген тур таңдау

![Activity](diagrams/03-activity.png)

### 4. Sequence: Жекелендірілген тур таңдау

![Sequence](diagrams/04-sequence.png)

### 5. ER диаграммасы

![ER](diagrams/05-er.png)

Деректер қоры (SQLite): [db/schema.sql](db/schema.sql), [db/queries.sql](db/queries.sql)

### 6. Архитектура (C4)

![Context](diagrams/05-c4-context.png)

![Container](diagrams/05-c4-container.png)

### 7. Интерфейс

Figma: https://www.figma.com/design/xgTo6gSrAXV9Jiq7MxnwBp/TravelAssist-prototype?node-id=0-1&p=f&t=76RvQKsHKchzYPJD-0

Прототип: [prototype.txt](prototype.txt)

![01-login](diagrams/ui/01-login.png)
![02-catalog](diagrams/ui/02-catalog.png)
![03-tour](diagrams/ui/03-tour.png)
![04-visa-select](diagrams/ui/04-visa-select.png)
![05-checklist](diagrams/ui/05-checklist.png)
![06-form](diagrams/ui/06-form.png)
![07-validation](diagrams/ui/07-validation.png)
![08-my-applications](diagrams/ui/08-my-applications.png)
![09-manager-dashboard](diagrams/ui/09-manager-dashboard.png)
![10-admin-rules](diagrams/ui/10-admin-rules.png)

### 8. Сапа

Тест-кейстер: [tests.md](docs/tests.md)

Жобалау үлгісі (State), қауіпсіздік (STRIDE), өнімділік талаптары: [quality.md](docs/quality.md)

Жобалау үлгісінің коды: [code/ApplicationState.php](code/ApplicationState.php)
