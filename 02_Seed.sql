IF DB_NAME()<>N'SMEKONRestaurant2027Lab' THROW 51000,'Wrong database',1;
IF EXISTS(SELECT 1 FROM dbo.Role) THROW 51000,'Seed requires empty schema',1;
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRAN;
INSERT dbo.Role(RoleName) VALUES(N'Admin'),(N'Cashier'),(N'Waiter'),(N'Chef'),(N'Manager');
INSERT dbo.Employee(RoleId,Name) VALUES(1,N'Admin Lab'),(2,N'Kasir Lab'),(3,N'Pelayan Lab'),(4,N'Chef Lab'),(5,N'Manajer Lab');
DECLARE @salt uniqueidentifier;
SET @salt=NEWID(); INSERT dbo.[User](EmployeeId,Username,Salt,PasswordHash) VALUES(1,N'admin',@salt,HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(36),@salt),N'Latihan123!')));
SET @salt=NEWID(); INSERT dbo.[User](EmployeeId,Username,Salt,PasswordHash) VALUES(2,N'kasir',@salt,HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(36),@salt),N'Latihan123!')));
SET @salt=NEWID(); INSERT dbo.[User](EmployeeId,Username,Salt,PasswordHash) VALUES(3,N'pelayan',@salt,HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(36),@salt),N'Latihan123!')));
SET @salt=NEWID(); INSERT dbo.[User](EmployeeId,Username,Salt,PasswordHash) VALUES(4,N'chef',@salt,HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(36),@salt),N'Latihan123!')));
SET @salt=NEWID(); INSERT dbo.[User](EmployeeId,Username,Salt,PasswordHash) VALUES(5,N'manajer',@salt,HASHBYTES('SHA2_256',CONCAT(CONVERT(nvarchar(36),@salt),N'Latihan123!')));

INSERT dbo.MemberTier(Name,MinPoints,DiscountPercent) VALUES(N'Silver',0,5),(N'Gold',100,10),(N'Platinum',500,15);
INSERT dbo.Customer(TierId,Name,Phone,Points) VALUES(NULL,N'Umum Demo',N'080000000001',0),(1,N'Ari Silver',N'080000000002',0),(2,N'Bela Gold',N'080000000003',100),(3,N'Citra Platinum',N'080000000004',500);
INSERT dbo.Category(Name) VALUES(N'Makanan'),(N'Minuman'),(N'Camilan');
INSERT dbo.Menu(CategoryId,Name,Price,Description) VALUES(1,N'Nasi Goreng',25000,N'Nasi dan telur'),(1,N'Mie Ayam',18000,N'Mie dan ayam'),(2,N'Es Teh',5000,N'Teh dingin'),(2,N'Kopi Susu',12000,N'Kopi susu'),(3,N'Pisang Goreng',15000,N'Camilan'),(1,N'Paket Keluarga',250000,N'Porsi keluarga');
INSERT dbo.RestaurantTable(TableNumber,Capacity) VALUES(N'T01',2),(N'T02',2),(N'T03',4),(N'T04',4),(N'T05',6),(N'T06',8);
INSERT dbo.PaymentMethod(Name) VALUES(N'Cash'),(N'QRIS Simulasi'),(N'Debit Simulasi');
INSERT dbo.Voucher(Code,DiscountType,DiscountValue,MinSpend,MaxDiscount,Quota,ValidFrom,ValidUntil) VALUES
(N'SMEKON10','Percent',10,50000,25000,100,'2026-12-01','2027-12-31'),
(N'NEWYEAR20','Percent',20,100000,50000,10,'2026-12-01','2027-12-31'),
(N'HEMAT15K','Fixed',15000,75000,15000,30,'2026-12-01','2027-12-31'),
(N'VIP25','Percent',25,200000,75000,5,'2026-12-01','2027-12-31'),
(N'EXPIRED','Fixed',10000,0,10000,1,'2020-01-01','2020-02-01'),
(N'ONEUSE','Fixed',5000,0,5000,1,'2026-12-01','2027-12-31');
INSERT dbo.Supplier(Name,Phone) VALUES(N'Pemasok Demo A',N'080000000011');
INSERT dbo.Ingredient(Name,Unit,Stock,MinStock) VALUES(N'Beras',N'gram',10000,1000),(N'Telur',N'butir',100,10),(N'Mie',N'gram',5000,500),(N'Ayam',N'gram',5000,500),(N'Teh',N'gram',500,50),(N'Kopi',N'gram',500,50),(N'Susu',N'ml',5000,500),(N'Pisang',N'buah',40,5);
INSERT dbo.RecipeDetail(MenuId,IngredientId,Quantity) VALUES(1,1,150),(1,2,1),(2,3,150),(2,4,100),(3,5,5),(4,6,10),(4,7,100),(5,8,2),(6,1,600),(6,2,4),(6,4,400);
COMMIT;
END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK; THROW; END CATCH;
