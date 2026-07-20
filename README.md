# Каталог товаров — учебное WEB-приложение (Delphi + IIS + MS SQL Server)

Трёхзвенное WEB-приложение классической архитектуры "клиент — сервер приложений — СУБД".

```
[ Браузер ]  <--HTTP-->  [ IIS + ISAPI-модуль на Delphi (WebBroker) ]  <--ADO-->  [ MS SQL Server ]
```

* **Клиент** — обычный браузер.
* **Сервер приложений** — ISAPI-расширение (`.dll`) на Delphi (WebBroker). Принимает HTTP-запросы через IIS, обращается к БД через ADO, формирует HTML.
* **СУБД** — MS SQL Server, таблицы `Categories` (1) — `Products` (∞).

Функциональность: список товаров с поиском и фильтром по категории, карточка товара, добавление/редактирование/удаление (CRUD).

## Структура репозитория

```
├── README.md
├── ProductCatalogWeb.dpr      — главный файл ISAPI-проекта
├── ProductCatalogWeb.dproj    — файл проекта Delphi
├── ProductCatalogWeb.res      — ресурсы проекта
├── sql/
│   └── create_database.sql    — создание БД, таблиц, индексов, тестовых данных
└── src/
    ├── WebModuleUnit1.pas/.dfm — маршрутизация запросов + генерация HTML
    └── DataModuleUnit1.pas     — подключение к SQL Server и все запросы (ADO)
```

## 1. База данных

Откройте `sql/create_database.sql` в SQL Server Management Studio (SSMS) и выполните (F5). Скрипт создаст базу `ProductCatalogDB`, таблицы, индексы и тестовые данные.

## 2. Сборка в Delphi

1. Откройте `ProductCatalogWeb.dproj`.
2. В `src/DataModuleUnit1.pas` поправьте константы `DB_SERVER`/`DB_NAME` под свой сервер.
3. Платформа — Windows 32-bit. `Project → Build`. На выходе — `ProductCatalogWeb.dll`.

## 3. Развёртывание в IIS

1. Включите в компонентах Windows: **Службы IIS → Разработка веб-приложений → Расширения ISAPI**.
2. Скопируйте `ProductCatalogWeb.dll` в `C:\inetpub\wwwroot\catalog\` (не в `Documents` — там ограничены права).
3. IIS Manager → Default Web Site → **Add Application**: alias `catalog`, физический путь — папка выше.
4. **ISAPI and CGI Restrictions** (уровень сервера) → добавить путь к dll → Allow.
5. **Handler Mappings** приложения → Add Module Mapping: путь `*`, модуль `IsapiModule`, исполняемый файл — путь к dll; в Request Restrictions снять галку "вызывать обработчик только для файлов"; поднять обработчик в начало списка.
6. Пул приложений (`DefaultAppPool`) → Advanced Settings → **Enable 32-Bit Applications = True**, перезапустить пул.
7. Выдать доступ к БД анонимной учётной записи IIS:
   ```sql
   USE master;
   CREATE LOGIN [NT AUTHORITY\IUSR] FROM WINDOWS;
   USE ProductCatalogDB;
   CREATE USER [NT AUTHORITY\IUSR] FOR LOGIN [NT AUTHORITY\IUSR];
   ALTER ROLE db_datareader ADD MEMBER [NT AUTHORITY\IUSR];
   ALTER ROLE db_datawriter ADD MEMBER [NT AUTHORITY\IUSR];
   ```

Проверка: `http://localhost/catalog/`

## Примечание по маршрутизации

Приложение использует один маршрут (`/`) и параметр строки запроса `action` (`?action=add`, `?action=edit&id=N` и т.д.) вместо классических "красивых" путей — это сделано для надёжности на разных конфигурациях IIS. Базовый псевдоним приложения (`/catalog`) задан константой `APP_BASE` в `WebModuleUnit1.pas`.
