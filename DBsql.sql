CREATE TABLE [PixelDB]
USE [PixelDB]
GO
CREATE SCHEMA [stg]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Categories](
	[CategoryID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK_Categories] PRIMARY KEY CLUSTERED 
(
	[CategoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Manufacturers](
	[ManufacturerID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK_Manufacturers] PRIMARY KEY CLUSTERED 
(
	[ManufacturerID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Suppliers](
	[SupplierID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK_Suppliers] PRIMARY KEY CLUSTERED 
(
	[SupplierID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Products](
	[ProductID] [int] IDENTITY(1,1) NOT NULL,
	[Article] [nvarchar](20) NOT NULL,
	[Name] [nvarchar](150) NOT NULL,
	[CategoryID] [int] NOT NULL,
	[Description] [nvarchar](500) NULL,
	[ManufacturerID] [int] NOT NULL,
	[SupplierID] [int] NOT NULL,
	[Price] [decimal](10, 2) NOT NULL,
	[Unit] [nvarchar](20) NOT NULL,
	[StockQuantity] [int] NOT NULL,
	[Discount] [decimal](5, 2) NOT NULL,
	[PhotoPath] [nvarchar](255) NULL,
 CONSTRAINT [PK_Products] PRIMARY KEY CLUSTERED 
(
	[ProductID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/* ---------------------------------------------------------------------
   3. ПРЕДСТАВЛЕНИЯ ДЛЯ ПРИЛОЖЕНИЯ (модули 2-4)
   --------------------------------------------------------------------- */
CREATE   VIEW [dbo].[vw_Products]
AS
SELECT p.ProductID,
       p.Article,
       p.[Name],
       c.[Name] AS Category,
       p.[Description],
       m.[Name] AS Manufacturer,
       s.[Name] AS Supplier,
       p.Price,
       p.Unit,
       p.StockQuantity,
       p.Discount,
       CAST(p.Price * (100 - p.Discount) / 100 AS DECIMAL(10,2)) AS FinalPrice,
       ISNULL(p.PhotoPath, N'picture.png') AS PhotoPath
FROM dbo.Products p
     JOIN dbo.Categories c ON c.CategoryID = p.CategoryID
     JOIN dbo.Manufacturers m ON m.ManufacturerID = p.ManufacturerID
     JOIN dbo.Suppliers s ON s.SupplierID = p.SupplierID;

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrderStatuses](
	[OrderStatusID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_OrderStatuses] PRIMARY KEY CLUSTERED 
(
	[OrderStatusID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PickupPoints](
	[PickupPointID] [int] IDENTITY(1,1) NOT NULL,
	[Address] [nvarchar](255) NOT NULL,
 CONSTRAINT [PK_PickupPoints] PRIMARY KEY CLUSTERED 
(
	[PickupPointID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Orders](
	[OrderID] [int] IDENTITY(1,1) NOT NULL,
	[Article] [nvarchar](20) NOT NULL,
	[OrderStatusID] [int] NOT NULL,
	[PickupPointID] [int] NOT NULL,
	[OrderDate] [date] NOT NULL,
	[IssueDate] [date] NOT NULL,
 CONSTRAINT [PK_Orders] PRIMARY KEY CLUSTERED 
(
	[OrderID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vw_Orders]
AS
SELECT o.OrderID,
       o.Article,
       os.[Name] AS StatusName,
       pp.Address AS PickupPointAddress,
       o.OrderDate,
       o.IssueDate
FROM dbo.Orders o
     JOIN dbo.OrderStatuses os ON os.OrderStatusID = o.OrderStatusID
     JOIN dbo.PickupPoints pp ON pp.PickupPointID = o.PickupPointID;

GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrderItems](
	[OrderID] [int] NOT NULL,
	[ProductID] [int] NOT NULL,
	[Quantity] [int] NOT NULL,
 CONSTRAINT [PK_OrderItems] PRIMARY KEY CLUSTERED 
(
	[OrderID] ASC,
	[ProductID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roles](
	[RoleID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED 
(
	[RoleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[UserID] [int] IDENTITY(1,1) NOT NULL,
	[FullName] [nvarchar](150) NOT NULL,
	[Login] [nvarchar](50) NOT NULL,
	[Password] [nvarchar](100) NOT NULL,
	[RoleID] [int] NOT NULL,
 CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [stg].[OrderItems](
	[OrderArticle] [nvarchar](255) NULL,
	[ProductArticle] [nvarchar](255) NULL,
	[Quantity] [nvarchar](255) NULL
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [stg].[Orders](
	[OrderArticle] [nvarchar](255) NULL,
	[StatusName] [nvarchar](255) NULL,
	[PickupPoint] [nvarchar](255) NULL,
	[OrderDate] [nvarchar](255) NULL,
	[IssueDate] [nvarchar](255) NULL
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [stg].[Products](
	[ProductArticle] [nvarchar](255) NULL,
	[ProductName] [nvarchar](255) NULL,
	[Category] [nvarchar](255) NULL,
	[Description] [nvarchar](500) NULL,
	[Manufacturer] [nvarchar](255) NULL,
	[Supplier] [nvarchar](255) NULL,
	[Price] [nvarchar](255) NULL,
	[Unit] [nvarchar](255) NULL,
	[StockQuantity] [nvarchar](255) NULL,
	[Discount] [nvarchar](255) NULL,
	[Photo] [nvarchar](255) NULL
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [stg].[Users](
	[FullName] [nvarchar](255) NULL,
	[RoleName] [nvarchar](255) NULL,
	[Login] [nvarchar](255) NULL,
	[Password] [nvarchar](255) NULL
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[Categories] ON 
GO
INSERT [dbo].[Categories] ([CategoryID], [Name]) VALUES (1, N'USB-концентраторы')
GO
INSERT [dbo].[Categories] ([CategoryID], [Name]) VALUES (2, N'Веб-камеры')
GO
INSERT [dbo].[Categories] ([CategoryID], [Name]) VALUES (3, N'Гарнитуры')
GO
INSERT [dbo].[Categories] ([CategoryID], [Name]) VALUES (4, N'Клавиатуры')
GO
INSERT [dbo].[Categories] ([CategoryID], [Name]) VALUES (5, N'Коврики')
GO
INSERT [dbo].[Categories] ([CategoryID], [Name]) VALUES (6, N'Мыши')
GO
SET IDENTITY_INSERT [dbo].[Categories] OFF
GO
SET IDENTITY_INSERT [dbo].[Manufacturers] ON 
GO
INSERT [dbo].[Manufacturers] ([ManufacturerID], [Name]) VALUES (1, N'KeyForge')
GO
INSERT [dbo].[Manufacturers] ([ManufacturerID], [Name]) VALUES (2, N'Nova Gear')
GO
INSERT [dbo].[Manufacturers] ([ManufacturerID], [Name]) VALUES (3, N'Orbit Devices')
GO
INSERT [dbo].[Manufacturers] ([ManufacturerID], [Name]) VALUES (4, N'Pulse Tech')
GO
INSERT [dbo].[Manufacturers] ([ManufacturerID], [Name]) VALUES (5, N'Vector Lab')
GO
SET IDENTITY_INSERT [dbo].[Manufacturers] OFF
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (1, 14, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (1, 16, 2)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (2, 6, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (2, 12, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (2, 13, 2)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (3, 29, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (3, 30, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (4, 11, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (4, 27, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (5, 1, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (5, 5, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (5, 25, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (6, 11, 2)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (6, 20, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (7, 5, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (7, 13, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (7, 17, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (8, 7, 2)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (8, 25, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (9, 16, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (9, 18, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (10, 3, 1)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (10, 16, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (11, 4, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (11, 19, 3)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (12, 5, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (12, 6, 4)
GO
INSERT [dbo].[OrderItems] ([OrderID], [ProductID], [Quantity]) VALUES (12, 20, 4)
GO
SET IDENTITY_INSERT [dbo].[Orders] ON 
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (1, N'PX-O003', 3, 1, CAST(N'2026-11-08' AS Date), CAST(N'2026-11-12' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (2, N'PX-O007', 1, 1, CAST(N'2026-11-16' AS Date), CAST(N'2026-11-20' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (3, N'PX-O011', 4, 1, CAST(N'2026-11-24' AS Date), CAST(N'2026-11-28' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (4, N'PX-O006', 4, 2, CAST(N'2026-11-14' AS Date), CAST(N'2026-11-17' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (5, N'PX-O010', 5, 2, CAST(N'2026-11-22' AS Date), CAST(N'2026-11-25' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (6, N'PX-O002', 1, 2, CAST(N'2026-11-06' AS Date), CAST(N'2026-11-09' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (7, N'PX-O004', 2, 3, CAST(N'2026-11-10' AS Date), CAST(N'2026-11-15' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (8, N'PX-O008', 3, 3, CAST(N'2026-11-18' AS Date), CAST(N'2026-11-23' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (9, N'PX-O012', 1, 3, CAST(N'2026-11-26' AS Date), CAST(N'2026-12-01' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (10, N'PX-O009', 2, 4, CAST(N'2026-11-20' AS Date), CAST(N'2026-11-22' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (11, N'PX-O005', 5, 4, CAST(N'2026-11-12' AS Date), CAST(N'2026-11-14' AS Date))
GO
INSERT [dbo].[Orders] ([OrderID], [Article], [OrderStatusID], [PickupPointID], [OrderDate], [IssueDate]) VALUES (12, N'PX-O001', 4, 4, CAST(N'2026-11-04' AS Date), CAST(N'2026-11-06' AS Date))
GO
SET IDENTITY_INSERT [dbo].[Orders] OFF
GO
SET IDENTITY_INSERT [dbo].[OrderStatuses] ON 
GO
INSERT [dbo].[OrderStatuses] ([OrderStatusID], [Name]) VALUES (1, N'В обработке')
GO
INSERT [dbo].[OrderStatuses] ([OrderStatusID], [Name]) VALUES (2, N'Выдан')
GO
INSERT [dbo].[OrderStatuses] ([OrderStatusID], [Name]) VALUES (3, N'Готов к выдаче')
GO
INSERT [dbo].[OrderStatuses] ([OrderStatusID], [Name]) VALUES (4, N'Новый')
GO
INSERT [dbo].[OrderStatuses] ([OrderStatusID], [Name]) VALUES (5, N'Отменен')
GO
SET IDENTITY_INSERT [dbo].[OrderStatuses] OFF
GO
SET IDENTITY_INSERT [dbo].[PickupPoints] ON 
GO
INSERT [dbo].[PickupPoints] ([PickupPointID], [Address]) VALUES (1, N'г. Учебный, пр. Мира, 31')
GO
INSERT [dbo].[PickupPoints] ([PickupPointID], [Address]) VALUES (2, N'г. Учебный, ул. Лесная, 8')
GO
INSERT [dbo].[PickupPoints] ([PickupPointID], [Address]) VALUES (3, N'г. Учебный, ул. Садовая, 5')
GO
INSERT [dbo].[PickupPoints] ([PickupPointID], [Address]) VALUES (4, N'г. Учебный, ул. Центральная, 12')
GO
SET IDENTITY_INSERT [dbo].[PickupPoints] OFF
GO
SET IDENTITY_INSERT [dbo].[Products] ON 
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (1, N'PX-003', N'Клавиатура беспроводная Air 75', 4, N'75 клавиш, Bluetooth, компактный корпус', 2, 1, CAST(3690.00 AS Decimal(10, 2)), N'шт.', 18, CAST(10.00 AS Decimal(5, 2)), N'images/PX-003.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (2, N'PX-006', N'Мышь Gaming M7', 6, N'Оптический сенсор 12000 DPI, 6 кнопок', 3, 1, CAST(2890.00 AS Decimal(10, 2)), N'шт.', 10, CAST(20.01 AS Decimal(5, 2)), N'images/PX-006.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (3, N'PX-010', N'Мышь Precision X', 6, N'Сенсор 26000 DPI, 8 кнопок', 1, 1, CAST(4590.00 AS Decimal(10, 2)), N'шт.', 35, CAST(12.00 AS Decimal(5, 2)), N'images/PX-010.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (4, N'PX-013', N'Гарнитура Office H1', 3, N'USB, поворотный микрофон', 5, 1, CAST(1990.00 AS Decimal(10, 2)), N'шт.', 62, CAST(0.00 AS Decimal(5, 2)), N'images/PX-013.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (5, N'PX-016', N'Веб-камера Vision C1', 2, N'720p, встроенный микрофон', 4, 1, CAST(1590.00 AS Decimal(10, 2)), N'шт.', 52, CAST(10.00 AS Decimal(5, 2)), N'images/PX-016.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (6, N'PX-020', N'Веб-камера Clip C5', 2, N'1080p, поворотное крепление', 2, 1, CAST(2690.00 AS Decimal(10, 2)), N'шт.', 68, CAST(20.00 AS Decimal(5, 2)), N'images/PX-020.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (7, N'PX-023', N'Коврик Desk XL', 5, N'900×400 мм, прошитый край', 3, 1, CAST(1490.00 AS Decimal(10, 2)), N'шт.', 0, CAST(11.00 AS Decimal(5, 2)), N'images/PX-023.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (8, N'PX-026', N'Концентратор Hub 4', 1, N'4 порта USB-A 3.0', 1, 1, CAST(1390.00 AS Decimal(10, 2)), N'шт.', 7, CAST(16.00 AS Decimal(5, 2)), N'images/PX-026.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (9, N'PX-030', N'Концентратор Dock 8', 1, N'USB-C, HDMI, Ethernet, картридер', 5, 1, CAST(5990.00 AS Decimal(10, 2)), N'шт.', 0, CAST(8.00 AS Decimal(5, 2)), NULL)
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (10, N'PX-029', N'Концентратор Travel 3', 1, N'3 порта USB-A, компактный корпус', 4, 2, CAST(990.50 AS Decimal(10, 2)), N'шт.', 36, CAST(0.00 AS Decimal(5, 2)), N'images/PX-029.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (11, N'PX-019', N'Веб-камера Meeting C3', 2, N'1080p, широкоугольная оптика', 3, 2, CAST(3890.00 AS Decimal(10, 2)), N'шт.', 21, CAST(14.00 AS Decimal(5, 2)), N'images/PX-019.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (12, N'PX-022', N'Коврик Speed M', 5, N'350×280 мм, нескользящее основание', 1, 2, CAST(790.50 AS Decimal(10, 2)), N'шт.', 3, CAST(0.00 AS Decimal(5, 2)), N'images/PX-022.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (13, N'PX-009', N'Мышь Travel Mini', 6, N'Bluetooth, компактная', 5, 2, CAST(1690.00 AS Decimal(10, 2)), N'шт.', 62, CAST(5.00 AS Decimal(5, 2)), N'images/PX-009.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (14, N'PX-012', N'Гарнитура Air H9', 3, N'Беспроводная, съемный микрофон', 4, 2, CAST(6590.00 AS Decimal(10, 2)), N'шт.', 26, CAST(18.00 AS Decimal(5, 2)), NULL)
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (15, N'PX-002', N'Клавиатура мембранная K104', 4, N'104 клавиши, USB, тихий ход', 3, 2, CAST(1490.00 AS Decimal(10, 2)), N'шт.', 32, CAST(9.99 AS Decimal(5, 2)), N'images/PX-002.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (16, N'PX-004', N'Клавиатура TKL Pro', 4, N'87 клавиш, механические переключатели', 4, 3, CAST(5290.00 AS Decimal(10, 2)), N'шт.', 49, CAST(19.99 AS Decimal(5, 2)), NULL)
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (17, N'PX-007', N'Мышь Silent M2', 6, N'Беспроводная, тихие кнопки', 2, 3, CAST(1290.00 AS Decimal(10, 2)), N'шт.', 0, CAST(25.00 AS Decimal(5, 2)), N'images/PX-007.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (18, N'PX-014', N'Гарнитура Studio H7', 3, N'50 мм динамики, регулируемое оголовье', 1, 3, CAST(4790.00 AS Decimal(10, 2)), N'шт.', 0, CAST(7.00 AS Decimal(5, 2)), N'images/PX-014.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (19, N'PX-017', N'Веб-камера Vision C2', 2, N'1080p, автофокус', 5, 3, CAST(3290.00 AS Decimal(10, 2)), N'шт.', 21, CAST(35.00 AS Decimal(5, 2)), N'images/PX-017.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (20, N'PX-024', N'Коврик RGB L', 5, N'800×300 мм, подсветка USB', 2, 3, CAST(2190.00 AS Decimal(10, 2)), N'шт.', 10, CAST(27.00 AS Decimal(5, 2)), NULL)
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (21, N'PX-027', N'Концентратор Hub 7', 1, N'7 портов USB-A, внешнее питание', 3, 3, CAST(2990.00 AS Decimal(10, 2)), N'шт.', 40, CAST(19.00 AS Decimal(5, 2)), N'images/PX-027.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (22, N'PX-028', N'Концентратор Type C 5', 1, N'USB-C, HDMI, 3 USB-A', 2, 4, CAST(3590.00 AS Decimal(10, 2)), N'шт.', 5, CAST(21.00 AS Decimal(5, 2)), N'images/PX-028.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (23, N'PX-025', N'Коврик Ergo Pad', 5, N'Подушка под запястье, 240×200 мм', 4, 4, CAST(990.00 AS Decimal(10, 2)), N'шт.', 22, CAST(6.00 AS Decimal(5, 2)), N'images/PX-025.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (24, N'PX-018', N'Веб-камера Stream C4', 2, N'4K, шторка приватности', 1, 4, CAST(7490.00 AS Decimal(10, 2)), N'шт.', 31, CAST(3.00 AS Decimal(5, 2)), N'images/PX-018.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (25, N'PX-021', N'Коврик Control S', 5, N'250×210 мм, тканевая поверхность', 5, 4, CAST(490.00 AS Decimal(10, 2)), N'шт.', 51, CAST(24.00 AS Decimal(5, 2)), N'images/PX-021.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (26, N'PX-015', N'Гарнитура Light H3', 3, N'Легкая конструкция, 3,5 мм', 3, 4, CAST(2390.50 AS Decimal(10, 2)), N'шт.', 62, CAST(22.00 AS Decimal(5, 2)), N'images/PX-015.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (27, N'PX-008', N'Мышь Ergo V1', 6, N'Вертикальная форма, USB', 4, 4, CAST(2490.50 AS Decimal(10, 2)), N'шт.', 3, CAST(30.00 AS Decimal(5, 2)), N'images/PX-008.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (28, N'PX-011', N'Гарнитура Sound H5', 3, N'Закрытые чашки, микрофон, 3,5 мм', 2, 4, CAST(2990.00 AS Decimal(10, 2)), N'шт.', 31, CAST(15.00 AS Decimal(5, 2)), N'images/PX-011.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (29, N'PX-005', N'Клавиатура Slim Office', 4, N'Низкопрофильные клавиши, USB', 5, 4, CAST(2190.00 AS Decimal(10, 2)), N'шт.', 62, CAST(20.00 AS Decimal(5, 2)), N'images/PX-005.png')
GO
INSERT [dbo].[Products] ([ProductID], [Article], [Name], [CategoryID], [Description], [ManufacturerID], [SupplierID], [Price], [Unit], [StockQuantity], [Discount], [PhotoPath]) VALUES (30, N'PX-001', N'Клавиатура механическая K68', 4, N'68 клавиш, USB-C, белая подсветка', 1, 4, CAST(4290.50 AS Decimal(10, 2)), N'шт.', 0, CAST(0.00 AS Decimal(5, 2)), N'images/PX-001.png')
GO
SET IDENTITY_INSERT [dbo].[Products] OFF
GO
SET IDENTITY_INSERT [dbo].[Roles] ON 
GO
INSERT [dbo].[Roles] ([RoleID], [Name]) VALUES (1, N'Администратор')
GO
INSERT [dbo].[Roles] ([RoleID], [Name]) VALUES (2, N'Клиент')
GO
INSERT [dbo].[Roles] ([RoleID], [Name]) VALUES (3, N'Менеджер')
GO
SET IDENTITY_INSERT [dbo].[Roles] OFF
GO
SET IDENTITY_INSERT [dbo].[Suppliers] ON 
GO
INSERT [dbo].[Suppliers] ([SupplierID], [Name]) VALUES (1, N'АО «Цифровой опт»')
GO
INSERT [dbo].[Suppliers] ([SupplierID], [Name]) VALUES (2, N'ООО «Вектор Поставка»')
GO
INSERT [dbo].[Suppliers] ([SupplierID], [Name]) VALUES (3, N'ООО «Периферия Плюс»')
GO
INSERT [dbo].[Suppliers] ([SupplierID], [Name]) VALUES (4, N'ООО «ТехноСклад»')
GO
SET IDENTITY_INSERT [dbo].[Suppliers] OFF
GO
SET IDENTITY_INSERT [dbo].[Users] ON 
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (1, N'Смирнова Анна Олеговна', N'px_admin1', N'Test3-01!', 1)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (2, N'Кузнецов Павел Игоревич', N'px_admin2', N'Test3-02!', 1)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (3, N'Орлова Мария Сергеевна', N'px_manager3', N'Test3-03!', 3)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (4, N'Волков Дмитрий Андреевич', N'px_manager4', N'Test3-04!', 3)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (5, N'Морозова Елена Викторовна', N'px_manager5', N'Test3-05!', 3)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (6, N'Соколов Артем Денисович', N'px_client6', N'Test3-06!', 2)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (7, N'Лебедева Ирина Максимовна', N'px_client7', N'Test3-07!', 2)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (8, N'Новиков Роман Алексеевич', N'px_client8', N'Test3-08!', 2)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (9, N'Федорова Ольга Ивановна', N'px_client9', N'Test3-09!', 2)
GO
INSERT [dbo].[Users] ([UserID], [FullName], [Login], [Password], [RoleID]) VALUES (10, N'Козлов Никита Романович', N'px_client10', N'Test3-10!', 2)
GO
SET IDENTITY_INSERT [dbo].[Users] OFF
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O001', N'PX-016', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O001', N'PX-020', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O001', N'PX-024', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O002', N'PX-024', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O002', N'PX-019', N'2')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O003', N'PX-012', N'1')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O003', N'PX-004', N'2')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O004', N'PX-016', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O004', N'PX-007', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O004', N'PX-009', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O005', N'PX-017', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O005', N'PX-013', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O006', N'PX-019', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O006', N'PX-008', N'1')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O007', N'PX-009', N'2')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O007', N'PX-020', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O007', N'PX-022', N'1')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O008', N'PX-023', N'2')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O008', N'PX-021', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O009', N'PX-010', N'1')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O009', N'PX-004', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O010', N'PX-021', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O010', N'PX-016', N'1')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O010', N'PX-003', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O011', N'PX-005', N'3')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O011', N'PX-001', N'4')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O012', N'PX-014', N'1')
GO
INSERT [stg].[OrderItems] ([OrderArticle], [ProductArticle], [Quantity]) VALUES (N'PX-O012', N'PX-004', N'1')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O001', N'Новый', N'г. Учебный, ул. Центральная, 12', N'2026-11-04', N'2026-11-06')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O002', N'В обработке', N'г. Учебный, ул. Лесная, 8', N'2026-11-06', N'2026-11-09')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O003', N'Готов к выдаче', N'г. Учебный, пр. Мира, 31', N'2026-11-08', N'2026-11-12')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O004', N'Выдан', N'г. Учебный, ул. Садовая, 5', N'2026-11-10', N'2026-11-15')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O005', N'Отменен', N'г. Учебный, ул. Центральная, 12', N'2026-11-12', N'2026-11-14')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O006', N'Новый', N'г. Учебный, ул. Лесная, 8', N'2026-11-14', N'2026-11-17')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O007', N'В обработке', N'г. Учебный, пр. Мира, 31', N'2026-11-16', N'2026-11-20')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O008', N'Готов к выдаче', N'г. Учебный, ул. Садовая, 5', N'2026-11-18', N'2026-11-23')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O009', N'Выдан', N'г. Учебный, ул. Центральная, 12', N'2026-11-20', N'2026-11-22')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O010', N'Отменен', N'г. Учебный, ул. Лесная, 8', N'2026-11-22', N'2026-11-25')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O011', N'Новый', N'г. Учебный, пр. Мира, 31', N'2026-11-24', N'2026-11-28')
GO
INSERT [stg].[Orders] ([OrderArticle], [StatusName], [PickupPoint], [OrderDate], [IssueDate]) VALUES (N'PX-O012', N'В обработке', N'г. Учебный, ул. Садовая, 5', N'2026-11-26', N'2026-12-01')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-001', N'Клавиатура механическая K68', N'Клавиатуры', N'68 клавиш, USB-C, белая подсветка', N'KeyForge', N'ООО «ТехноСклад»', N'4290.50', N'шт.', N'0', N'0.00', N'images/PX-001.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-002', N'Клавиатура мембранная K104', N'Клавиатуры', N'104 клавиши, USB, тихий ход', N'Orbit Devices', N'ООО «Вектор Поставка»', N'1490.00', N'шт.', N'32', N'9.99', N'images/PX-002.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-003', N'Клавиатура беспроводная Air 75', N'Клавиатуры', N'75 клавиш, Bluetooth, компактный корпус', N'Nova Gear', N'АО «Цифровой опт»', N'3690.00', N'шт.', N'18', N'10.00', N'images/PX-003.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-004', N'Клавиатура TKL Pro', N'Клавиатуры', N'87 клавиш, механические переключатели', N'Pulse Tech', N'ООО «Периферия Плюс»', N'5290.00', N'шт.', N'49', N'19.99', N'')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-005', N'Клавиатура Slim Office', N'Клавиатуры', N'Низкопрофильные клавиши, USB', N'Vector Lab', N'ООО «ТехноСклад»', N'2190.00', N'шт.', N'62', N'20.00', N'images/PX-005.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-006', N'Мышь Gaming M7', N'Мыши', N'Оптический сенсор 12000 DPI, 6 кнопок', N'Orbit Devices', N'АО «Цифровой опт»', N'2890.00', N'шт.', N'10', N'20.01', N'images/PX-006.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-007', N'Мышь Silent M2', N'Мыши', N'Беспроводная, тихие кнопки', N'Nova Gear', N'ООО «Периферия Плюс»', N'1290.00', N'шт.', N'0', N'25.00', N'images/PX-007.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-008', N'Мышь Ergo V1', N'Мыши', N'Вертикальная форма, USB', N'Pulse Tech', N'ООО «ТехноСклад»', N'2490.50', N'шт.', N'3', N'30.00', N'images/PX-008.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-009', N'Мышь Travel Mini', N'Мыши', N'Bluetooth, компактная', N'Vector Lab', N'ООО «Вектор Поставка»', N'1690.00', N'шт.', N'62', N'5.00', N'images/PX-009.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-010', N'Мышь Precision X', N'Мыши', N'Сенсор 26000 DPI, 8 кнопок', N'KeyForge', N'АО «Цифровой опт»', N'4590.00', N'шт.', N'35', N'12.00', N'images/PX-010.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-011', N'Гарнитура Sound H5', N'Гарнитуры', N'Закрытые чашки, микрофон, 3,5 мм', N'Nova Gear', N'ООО «ТехноСклад»', N'2990.00', N'шт.', N'31', N'15.00', N'images/PX-011.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-012', N'Гарнитура Air H9', N'Гарнитуры', N'Беспроводная, съемный микрофон', N'Pulse Tech', N'ООО «Вектор Поставка»', N'6590.00', N'шт.', N'26', N'18.00', N'')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-013', N'Гарнитура Office H1', N'Гарнитуры', N'USB, поворотный микрофон', N'Vector Lab', N'АО «Цифровой опт»', N'1990.00', N'шт.', N'62', N'0.00', N'images/PX-013.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-014', N'Гарнитура Studio H7', N'Гарнитуры', N'50 мм динамики, регулируемое оголовье', N'KeyForge', N'ООО «Периферия Плюс»', N'4790.00', N'шт.', N'0', N'7.00', N'images/PX-014.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-015', N'Гарнитура Light H3', N'Гарнитуры', N'Легкая конструкция, 3,5 мм', N'Orbit Devices', N'ООО «ТехноСклад»', N'2390.50', N'шт.', N'62', N'22.00', N'images/PX-015.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-016', N'Веб-камера Vision C1', N'Веб-камеры', N'720p, встроенный микрофон', N'Pulse Tech', N'АО «Цифровой опт»', N'1590.00', N'шт.', N'52', N'10.00', N'images/PX-016.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-017', N'Веб-камера Vision C2', N'Веб-камеры', N'1080p, автофокус', N'Vector Lab', N'ООО «Периферия Плюс»', N'3290.00', N'шт.', N'21', N'35.00', N'images/PX-017.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-018', N'Веб-камера Stream C4', N'Веб-камеры', N'4K, шторка приватности', N'KeyForge', N'ООО «ТехноСклад»', N'7490.00', N'шт.', N'31', N'3.00', N'images/PX-018.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-019', N'Веб-камера Meeting C3', N'Веб-камеры', N'1080p, широкоугольная оптика', N'Orbit Devices', N'ООО «Вектор Поставка»', N'3890.00', N'шт.', N'21', N'14.00', N'images/PX-019.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-020', N'Веб-камера Clip C5', N'Веб-камеры', N'1080p, поворотное крепление', N'Nova Gear', N'АО «Цифровой опт»', N'2690.00', N'шт.', N'68', N'20.00', N'images/PX-020.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-021', N'Коврик Control S', N'Коврики', N'250×210 мм, тканевая поверхность', N'Vector Lab', N'ООО «ТехноСклад»', N'490.00', N'шт.', N'51', N'24.00', N'images/PX-021.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-022', N'Коврик Speed M', N'Коврики', N'350×280 мм, нескользящее основание', N'KeyForge', N'ООО «Вектор Поставка»', N'790.50', N'шт.', N'3', N'0.00', N'images/PX-022.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-023', N'Коврик Desk XL', N'Коврики', N'900×400 мм, прошитый край', N'Orbit Devices', N'АО «Цифровой опт»', N'1490.00', N'шт.', N'0', N'11.00', N'images/PX-023.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-024', N'Коврик RGB L', N'Коврики', N'800×300 мм, подсветка USB', N'Nova Gear', N'ООО «Периферия Плюс»', N'2190.00', N'шт.', N'10', N'27.00', N'')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-025', N'Коврик Ergo Pad', N'Коврики', N'Подушка под запястье, 240×200 мм', N'Pulse Tech', N'ООО «ТехноСклад»', N'990.00', N'шт.', N'22', N'6.00', N'images/PX-025.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-026', N'Концентратор Hub 4', N'USB-концентраторы', N'4 порта USB-A 3.0', N'KeyForge', N'АО «Цифровой опт»', N'1390.00', N'шт.', N'7', N'16.00', N'images/PX-026.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-027', N'Концентратор Hub 7', N'USB-концентраторы', N'7 портов USB-A, внешнее питание', N'Orbit Devices', N'ООО «Периферия Плюс»', N'2990.00', N'шт.', N'40', N'19.00', N'images/PX-027.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-028', N'Концентратор Type C 5', N'USB-концентраторы', N'USB-C, HDMI, 3 USB-A', N'Nova Gear', N'ООО «ТехноСклад»', N'3590.00', N'шт.', N'5', N'21.00', N'images/PX-028.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-029', N'Концентратор Travel 3', N'USB-концентраторы', N'3 порта USB-A, компактный корпус', N'Pulse Tech', N'ООО «Вектор Поставка»', N'990.50', N'шт.', N'36', N'0.00', N'images/PX-029.png')
GO
INSERT [stg].[Products] ([ProductArticle], [ProductName], [Category], [Description], [Manufacturer], [Supplier], [Price], [Unit], [StockQuantity], [Discount], [Photo]) VALUES (N'PX-030', N'Концентратор Dock 8', N'USB-концентраторы', N'USB-C, HDMI, Ethernet, картридер', N'Vector Lab', N'АО «Цифровой опт»', N'5990.00', N'шт.', N'0', N'8.00', N'')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Смирнова Анна Олеговна', N'Администратор', N'px_admin1', N'Test3-01!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Кузнецов Павел Игоревич', N'Администратор', N'px_admin2', N'Test3-02!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Орлова Мария Сергеевна', N'Менеджер', N'px_manager3', N'Test3-03!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Волков Дмитрий Андреевич', N'Менеджер', N'px_manager4', N'Test3-04!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Морозова Елена Викторовна', N'Менеджер', N'px_manager5', N'Test3-05!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Соколов Артем Денисович', N'Клиент', N'px_client6', N'Test3-06!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Лебедева Ирина Максимовна', N'Клиент', N'px_client7', N'Test3-07!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Новиков Роман Алексеевич', N'Клиент', N'px_client8', N'Test3-08!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Федорова Ольга Ивановна', N'Клиент', N'px_client9', N'Test3-09!')
GO
INSERT [stg].[Users] ([FullName], [RoleName], [Login], [Password]) VALUES (N'Козлов Никита Романович', N'Клиент', N'px_client10', N'Test3-10!')
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Categories] ADD  CONSTRAINT [UQ_Categories_Name] UNIQUE NONCLUSTERED 
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Manufacturers] ADD  CONSTRAINT [UQ_Manufacturers_Name] UNIQUE NONCLUSTERED 
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_OrderItems_ProductID] ON [dbo].[OrderItems]
(
	[ProductID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Orders] ADD  CONSTRAINT [UQ_Orders_Article] UNIQUE NONCLUSTERED 
(
	[Article] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[OrderStatuses] ADD  CONSTRAINT [UQ_OrderStatuses_Name] UNIQUE NONCLUSTERED 
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[PickupPoints] ADD  CONSTRAINT [UQ_PickupPoints_Address] UNIQUE NONCLUSTERED 
(
	[Address] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Products] ADD  CONSTRAINT [UQ_Products_Article] UNIQUE NONCLUSTERED 
(
	[Article] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Roles] ADD  CONSTRAINT [UQ_Roles_Name] UNIQUE NONCLUSTERED 
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Suppliers] ADD  CONSTRAINT [UQ_Suppliers_Name] UNIQUE NONCLUSTERED 
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [UQ_Users_Login] UNIQUE NONCLUSTERED 
(
	[Login] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Products] ADD  CONSTRAINT [DF_Products_Discount]  DEFAULT ((0)) FOR [Discount]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [FK_OrderItems_Orders]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [FK_OrderItems_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [FK_OrderItems_Products]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [FK_Orders_OrderStatuses] FOREIGN KEY([OrderStatusID])
REFERENCES [dbo].[OrderStatuses] ([OrderStatusID])
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [FK_Orders_OrderStatuses]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [FK_Orders_PickupPoints] FOREIGN KEY([PickupPointID])
REFERENCES [dbo].[PickupPoints] ([PickupPointID])
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [FK_Orders_PickupPoints]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [FK_Products_Categories] FOREIGN KEY([CategoryID])
REFERENCES [dbo].[Categories] ([CategoryID])
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [FK_Products_Categories]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [FK_Products_Manufacturers] FOREIGN KEY([ManufacturerID])
REFERENCES [dbo].[Manufacturers] ([ManufacturerID])
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [FK_Products_Manufacturers]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [FK_Products_Suppliers] FOREIGN KEY([SupplierID])
REFERENCES [dbo].[Suppliers] ([SupplierID])
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [FK_Products_Suppliers]
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD  CONSTRAINT [FK_Users_Roles] FOREIGN KEY([RoleID])
REFERENCES [dbo].[Roles] ([RoleID])
GO
ALTER TABLE [dbo].[Users] CHECK CONSTRAINT [FK_Users_Roles]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [CK_OrderItems_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [CK_OrderItems_Quantity]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [CK_Orders_Dates] CHECK  (([IssueDate]>=[OrderDate]))
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [CK_Orders_Dates]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [CK_Products_Discount] CHECK  (([Discount]>=(0) AND [Discount]<=(100)))
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [CK_Products_Discount]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [CK_Products_Price] CHECK  (([Price]>=(0)))
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [CK_Products_Price]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [CK_Products_Stock] CHECK  (([StockQuantity]>=(0)))
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [CK_Products_Stock]
GO
USE [master]
GO
ALTER DATABASE [PixelDB] SET  READ_WRITE 
GO
