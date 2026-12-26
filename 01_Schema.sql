
IF DB_NAME() <> N'SMEKONRestaurant2027Lab' THROW 51000,'Wrong database',1;
IF EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0) THROW 51000,'Database must be empty',1;
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRAN;
CREATE TABLE dbo.[Role](
 [RoleId] int IDENTITY(1,1) PRIMARY KEY,
 [RoleName] nvarchar(30) NOT NULL UNIQUE
);
CREATE TABLE dbo.[Employee](
 [EmployeeId] int IDENTITY(1,1) PRIMARY KEY,
 [RoleId] int NOT NULL REFERENCES dbo.[Role]([RoleId]),
 [Name] nvarchar(80) NOT NULL,
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[User](
 [UserId] int IDENTITY(1,1) PRIMARY KEY,
 [EmployeeId] int NOT NULL UNIQUE REFERENCES dbo.[Employee]([EmployeeId]),
 [Username] nvarchar(40) NOT NULL UNIQUE,
 [Salt] uniqueidentifier NOT NULL,
 [PasswordHash] varbinary(32) NOT NULL,
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[MemberTier](
 [TierId] int IDENTITY(1,1) PRIMARY KEY,
 [Name] nvarchar(30) NOT NULL UNIQUE,
 [MinPoints] int NOT NULL UNIQUE CHECK(MinPoints>=0),
 [DiscountPercent] int NOT NULL CHECK(DiscountPercent BETWEEN 0 AND 100)
);
CREATE TABLE dbo.[Customer](
 [CustomerId] int IDENTITY(1,1) PRIMARY KEY,
 [TierId] int NULL REFERENCES dbo.[MemberTier]([TierId]),
 [Name] nvarchar(80) NOT NULL,
 [Phone] nvarchar(20) NULL,
 [Points] int NOT NULL DEFAULT 0 CHECK(Points>=0),
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[Category](
 [CategoryId] int IDENTITY(1,1) PRIMARY KEY,
 [Name] nvarchar(40) NOT NULL UNIQUE,
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[Menu](
 [MenuId] int IDENTITY(1,1) PRIMARY KEY,
 [CategoryId] int NOT NULL REFERENCES dbo.[Category]([CategoryId]),
 [Name] nvarchar(80) NOT NULL UNIQUE,
 [Price] decimal(14,0) NOT NULL CHECK(Price>0),
 [Description] nvarchar(200) NULL,
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[RestaurantTable](
 [TableId] int IDENTITY(1,1) PRIMARY KEY,
 [TableNumber] nvarchar(15) NOT NULL UNIQUE,
 [Capacity] int NOT NULL CHECK(Capacity BETWEEN 1 AND 20),
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[Reservation](
 [ReservationId] int IDENTITY(1,1) PRIMARY KEY,
 [TableId] int NOT NULL REFERENCES dbo.[RestaurantTable]([TableId]),
 [CustomerId] int NOT NULL REFERENCES dbo.[Customer]([CustomerId]),
 [EmployeeId] int NOT NULL REFERENCES dbo.[Employee]([EmployeeId]),
 [StartAt] datetime2(0) NOT NULL,
 [EndAt] datetime2(0) NOT NULL,
 [Pax] int NOT NULL CHECK(Pax BETWEEN 1 AND 20),
 [Status] nvarchar(25) NOT NULL CHECK([Status] IN ('Booked','Seated','Completed','Cancelled')) ,
 CHECK(StartAt<EndAt)
);
CREATE TABLE dbo.[OrderHeader](
 [OrderId] int IDENTITY(1,1) PRIMARY KEY,
 [CustomerId] int NULL REFERENCES dbo.[Customer]([CustomerId]),
 [EmployeeId] int NOT NULL REFERENCES dbo.[Employee]([EmployeeId]),
 [TableId] int NULL REFERENCES dbo.[RestaurantTable]([TableId]),
 [ReservationId] int NULL REFERENCES dbo.[Reservation]([ReservationId]),
 [OrderType] nvarchar(25) NOT NULL CHECK([OrderType] IN ('DineIn','Takeaway')),
 [OrderDate] datetime2(0) NOT NULL,
 [Pax] int NOT NULL CHECK(Pax BETWEEN 1 AND 20),
 [PlannedEnd] datetime2(0) NULL,
 [Status] nvarchar(25) NOT NULL CHECK([Status] IN ('Draft','Pending','Cooking','Ready','Served','Paid','Cancelled')) ,
 CHECK((OrderType='DineIn' AND TableId IS NOT NULL) OR (OrderType='Takeaway' AND TableId IS NULL AND ReservationId IS NULL))
);
CREATE TABLE dbo.[OrderDetail](
 [DetailId] int IDENTITY(1,1) PRIMARY KEY,
 [OrderId] int NOT NULL REFERENCES dbo.[OrderHeader]([OrderId]),
 [MenuId] int NOT NULL REFERENCES dbo.[Menu]([MenuId]),
 [Quantity] int NOT NULL CHECK(Quantity BETWEEN 1 AND 99),
 [UnitPrice] decimal(14,0) NOT NULL CHECK(UnitPrice>0),
 [Note] nvarchar(200) NULL
);
CREATE TABLE dbo.[OrderStatusHistory](
 [HistoryId] int IDENTITY(1,1) PRIMARY KEY,
 [OrderId] int NOT NULL REFERENCES dbo.[OrderHeader]([OrderId]),
 [EmployeeId] int NOT NULL REFERENCES dbo.[Employee]([EmployeeId]),
 [Status] nvarchar(25) NOT NULL CHECK([Status] IN ('Draft','Pending','Cooking','Ready','Served','Paid','Cancelled')),
 [ChangedAt] datetime2(0) NOT NULL
);
CREATE TABLE dbo.[PaymentMethod](
 [MethodId] int IDENTITY(1,1) PRIMARY KEY,
 [Name] nvarchar(30) NOT NULL UNIQUE,
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[Payment](
 [PaymentId] int IDENTITY(1,1) PRIMARY KEY,
 [OrderId] int NOT NULL UNIQUE REFERENCES dbo.[OrderHeader]([OrderId]),
 [MethodId] int NOT NULL REFERENCES dbo.[PaymentMethod]([MethodId]),
 [EmployeeId] int NOT NULL REFERENCES dbo.[Employee]([EmployeeId]),
 [PaidAt] datetime2(0) NOT NULL,
 [Subtotal] decimal(14,0) NOT NULL CHECK([Subtotal]>=0),
 [MemberDiscount] decimal(14,0) NOT NULL CHECK([MemberDiscount]>=0),
 [VoucherDiscount] decimal(14,0) NOT NULL CHECK([VoucherDiscount]>=0),
 [ServiceCharge] decimal(14,0) NOT NULL CHECK([ServiceCharge]>=0),
 [Tax] decimal(14,0) NOT NULL CHECK([Tax]>=0),
 [GrandTotal] decimal(14,0) NOT NULL CHECK([GrandTotal]>=0),
 [PaidAmount] decimal(14,0) NOT NULL CHECK([PaidAmount]>=0),
 [ChangeAmount] decimal(14,0) NOT NULL CHECK([ChangeAmount]>=0) ,
 CHECK(PaidAmount>=GrandTotal AND ChangeAmount=PaidAmount-GrandTotal),
 CHECK(GrandTotal=Subtotal-MemberDiscount-VoucherDiscount+ServiceCharge+Tax)
);
CREATE TABLE dbo.[Voucher](
 [VoucherId] int IDENTITY(1,1) PRIMARY KEY,
 [Code] nvarchar(30) NOT NULL UNIQUE,
 [DiscountType] nvarchar(25) NOT NULL CHECK([DiscountType] IN ('Percent','Fixed')),
 [DiscountValue] decimal(14,0) NOT NULL CHECK(DiscountValue>0),
 [MinSpend] decimal(14,0) NOT NULL CHECK([MinSpend]>=0),
 [MaxDiscount] decimal(14,0) NOT NULL CHECK(MaxDiscount>0),
 [Quota] int NOT NULL CHECK(Quota>0),
 [ValidFrom] datetime2(0) NOT NULL,
 [ValidUntil] datetime2(0) NOT NULL,
 [IsActive] bit NOT NULL DEFAULT 1 ,
 CHECK(ValidFrom<ValidUntil),
 CHECK(DiscountType<>'Percent' OR DiscountValue<=100)
);
CREATE TABLE dbo.[VoucherUsage](
 [UsageId] int IDENTITY(1,1) PRIMARY KEY,
 [VoucherId] int NOT NULL REFERENCES dbo.[Voucher]([VoucherId]),
 [OrderId] int NOT NULL UNIQUE REFERENCES dbo.[OrderHeader]([OrderId]),
 [DiscountAmount] decimal(14,0) NOT NULL CHECK(DiscountAmount>0),
 [UsedAt] datetime2(0) NOT NULL
);
CREATE TABLE dbo.[PointHistory](
 [PointHistoryId] int IDENTITY(1,1) PRIMARY KEY,
 [CustomerId] int NOT NULL REFERENCES dbo.[Customer]([CustomerId]),
 [OrderId] int NOT NULL UNIQUE REFERENCES dbo.[OrderHeader]([OrderId]),
 [Points] int NOT NULL CHECK(Points>0),
 [CreatedAt] datetime2(0) NOT NULL
);
CREATE TABLE dbo.[Supplier](
 [SupplierId] int IDENTITY(1,1) PRIMARY KEY,
 [Name] nvarchar(80) NOT NULL UNIQUE,
 [Phone] nvarchar(20) NULL,
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[Ingredient](
 [IngredientId] int IDENTITY(1,1) PRIMARY KEY,
 [Name] nvarchar(80) NOT NULL UNIQUE,
 [Unit] nvarchar(20) NOT NULL,
 [Stock] decimal(14,3) NOT NULL CHECK([Stock]>=0),
 [MinStock] decimal(14,3) NOT NULL CHECK([MinStock]>=0),
 [IsActive] bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.[RecipeDetail](
 [RecipeId] int IDENTITY(1,1) PRIMARY KEY,
 [MenuId] int NOT NULL REFERENCES dbo.[Menu]([MenuId]),
 [IngredientId] int NOT NULL REFERENCES dbo.[Ingredient]([IngredientId]),
 [Quantity] decimal(14,3) NOT NULL CHECK(Quantity>0) ,
 UNIQUE(MenuId,IngredientId)
);
CREATE TABLE dbo.[StockMovement](
 [MovementId] int IDENTITY(1,1) PRIMARY KEY,
 [IngredientId] int NOT NULL REFERENCES dbo.[Ingredient]([IngredientId]),
 [SupplierId] int NULL REFERENCES dbo.[Supplier]([SupplierId]),
 [OrderId] int NULL REFERENCES dbo.[OrderHeader]([OrderId]),
 [EmployeeId] int NOT NULL REFERENCES dbo.[Employee]([EmployeeId]),
 [MovementType] nvarchar(25) NOT NULL CHECK([MovementType] IN ('In','Out','Consume')),
 [Quantity] decimal(14,3) NOT NULL CHECK(Quantity>0),
 [MovedAt] datetime2(0) NOT NULL,
 [Note] nvarchar(200) NULL
);
CREATE TABLE dbo.[AuditLog](
 [AuditId] int IDENTITY(1,1) PRIMARY KEY,
 [EmployeeId] int NOT NULL REFERENCES dbo.[Employee]([EmployeeId]),
 [Action] nvarchar(50) NOT NULL,
 [Entity] nvarchar(40) NOT NULL,
 [EntityId] int NULL,
 [CreatedAt] datetime2(0) NOT NULL,
 [Note] nvarchar(200) NULL
);
CREATE UNIQUE INDEX UX_ReservationOrder ON dbo.OrderHeader(ReservationId) WHERE ReservationId IS NOT NULL;
CREATE INDEX IX_Reservation_TableTime ON dbo.Reservation(TableId,StartAt,EndAt,Status);
CREATE INDEX IX_Order_TableStatus ON dbo.OrderHeader(TableId,Status);
CREATE INDEX IX_Detail_Order ON dbo.OrderDetail(OrderId);
CREATE INDEX IX_VoucherUsage_Voucher ON dbo.VoucherUsage(VoucherId);
COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
