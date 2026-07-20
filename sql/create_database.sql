-- =========================================================
-- "Каталог товаров" — учебное WEB-приложение
-- Delphi (WebBroker/ISAPI) + IIS + MS SQL Server
--
-- Скрипт создаёт базу данных, таблицы со связью
-- (Categories 1 --- * Products), индексы и тестовые данные.
-- Выполнять в SQL Server Management Studio (SSMS) под
-- учётной записью с правами CREATE DATABASE.
-- =========================================================

IF DB_ID('ProductCatalogDB') IS NOT NULL
    DROP DATABASE ProductCatalogDB;
GO

CREATE DATABASE ProductCatalogDB;
GO

USE ProductCatalogDB;
GO

-- ---------------------------------------------------------
-- Таблица категорий
-- ---------------------------------------------------------
CREATE TABLE Categories (
    CategoryID    INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName  NVARCHAR(100) NOT NULL
);
GO

-- ---------------------------------------------------------
-- Таблица товаров (связь "многие к одному" с Categories)
-- ---------------------------------------------------------
CREATE TABLE Products (
    ProductID     INT IDENTITY(1,1) PRIMARY KEY,
    ProductName   NVARCHAR(200)   NOT NULL,
    CategoryID    INT             NOT NULL
        CONSTRAINT FK_Products_Categories
        REFERENCES Categories(CategoryID),
    Price         DECIMAL(10,2)   NOT NULL DEFAULT 0,
    Quantity      INT             NOT NULL DEFAULT 0,
    Description   NVARCHAR(MAX)   NULL,
    DateAdded     DATETIME        NOT NULL DEFAULT GETDATE()
);
GO

-- Индекс по внешнему ключу — ускоряет фильтрацию по категории
CREATE INDEX IX_Products_CategoryID ON Products(CategoryID);
GO

-- Индекс по названию — ускоряет поиск (LIKE '%...%')
CREATE INDEX IX_Products_ProductName ON Products(ProductName);
GO

-- =========================================================
-- Тестовые данные
-- =========================================================
INSERT INTO Categories (CategoryName) VALUES
 (N'Ноутбуки'),
 (N'Смартфоны'),
 (N'Аксессуары'),
 (N'Периферия');
GO

INSERT INTO Products (ProductName, CategoryID, Price, Quantity, Description) VALUES
 (N'ASUS ROG Strix G15',        1,  89990.00, 5,  N'Игровой ноутбук, RTX 3060, 16 ГБ ОЗУ'),
 (N'Lenovo ThinkPad E14',       1,  64990.00, 8,  N'Ноутбук для офиса и учёбы'),
 (N'Samsung Galaxy Z Fold',     2, 149990.00, 3,  N'Смартфон с гибким экраном'),
 (N'iPhone 14',                 2,  79990.00, 10, N'Смартфон Apple'),
 (N'XREAL One',                 3,  39990.00, 4,  N'AR-очки для просмотра видео и работы'),
 (N'Беспроводная мышь Logitech',4,   1990.00, 25, N'Эргономичная мышь'),
 (N'Механическая клавиатура',   4,   6990.00, 12, N'RGB-подсветка, переключатели Blue');
GO

-- Проверка
SELECT p.ProductID, p.ProductName, c.CategoryName, p.Price, p.Quantity
FROM Products p
JOIN Categories c ON c.CategoryID = p.CategoryID
ORDER BY p.ProductName;
GO
