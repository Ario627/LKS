CREATE DATABASE IF NOT EXISTS `SMEKONRestaurant2027Lab`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `SMEKONRestaurant2027Lab`;

CREATE TABLE `Role` (
  `RoleId` INT NOT NULL AUTO_INCREMENT,
  `RoleName` VARCHAR(30) NOT NULL UNIQUE,
  PRIMARY KEY (`RoleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Employee` (
  `EmployeeId` INT NOT NULL AUTO_INCREMENT,
  `RoleId` INT NOT NULL,
  `Name` VARCHAR(80) NOT NULL,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`EmployeeId`),
  CONSTRAINT `FK_Employee_Role` FOREIGN KEY (`RoleId`) REFERENCES `Role` (`RoleId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `User` (
  `UserId` INT NOT NULL AUTO_INCREMENT,
  `EmployeeId` INT NOT NULL UNIQUE,
  `Username` VARCHAR(40) NOT NULL UNIQUE,
  `Salt` CHAR(36) NOT NULL,
  `PasswordHash` BINARY(32) NOT NULL,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`UserId`),
  CONSTRAINT `FK_User_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `MemberTier` (
  `TierId` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(30) NOT NULL UNIQUE,
  `MinPoints` INT NOT NULL UNIQUE CHECK (`MinPoints` >= 0),
  `DiscountPercent` INT NOT NULL CHECK (`DiscountPercent` BETWEEN 0 AND 100),
  PRIMARY KEY (`TierId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Customer` (
  `CustomerId` INT NOT NULL AUTO_INCREMENT,
  `TierId` INT NULL,
  `Name` VARCHAR(80) NOT NULL,
  `Phone` VARCHAR(20) NULL,
  `Points` INT NOT NULL DEFAULT 0 CHECK (`Points` >= 0),
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`CustomerId`),
  CONSTRAINT `FK_Customer_MemberTier` FOREIGN KEY (`TierId`) REFERENCES `MemberTier` (`TierId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Category` (
  `CategoryId` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(40) NOT NULL UNIQUE,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`CategoryId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Menu` (
  `MenuId` INT NOT NULL AUTO_INCREMENT,
  `CategoryId` INT NOT NULL,
  `Name` VARCHAR(80) NOT NULL UNIQUE,
  `Price` DECIMAL(14,0) NOT NULL CHECK (`Price` > 0),
  `Description` VARCHAR(200) NULL,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`MenuId`),
  CONSTRAINT `FK_Menu_Category` FOREIGN KEY (`CategoryId`) REFERENCES `Category` (`CategoryId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `RestaurantTable` (
  `TableId` INT NOT NULL AUTO_INCREMENT,
  `TableNumber` VARCHAR(15) NOT NULL UNIQUE,
  `Capacity` INT NOT NULL CHECK (`Capacity` BETWEEN 1 AND 20),
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`TableId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Reservation` (
  `ReservationId` INT NOT NULL AUTO_INCREMENT,
  `TableId` INT NOT NULL,
  `CustomerId` INT NOT NULL,
  `EmployeeId` INT NOT NULL,
  `StartAt` DATETIME NOT NULL,
  `EndAt` DATETIME NOT NULL,
  `Pax` INT NOT NULL CHECK (`Pax` BETWEEN 1 AND 20),
  `Status` VARCHAR(25) NOT NULL CHECK (`Status` IN ('Booked', 'Seated', 'Completed', 'Cancelled')),
  PRIMARY KEY (`ReservationId`),
  CONSTRAINT `FK_Reservation_RestaurantTable` FOREIGN KEY (`TableId`) REFERENCES `RestaurantTable` (`TableId`),
  CONSTRAINT `FK_Reservation_Customer` FOREIGN KEY (`CustomerId`) REFERENCES `Customer` (`CustomerId`),
  CONSTRAINT `FK_Reservation_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`),
  CHECK (`StartAt` < `EndAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `OrderHeader` (
  `OrderId` INT NOT NULL AUTO_INCREMENT,
  `CustomerId` INT NULL,
  `EmployeeId` INT NOT NULL,
  `TableId` INT NULL,
  `ReservationId` INT NULL,
  `OrderType` VARCHAR(25) NOT NULL CHECK (`OrderType` IN ('DineIn', 'Takeaway')),
  `OrderDate` DATETIME NOT NULL,
  `Pax` INT NOT NULL CHECK (`Pax` BETWEEN 1 AND 20),
  `PlannedEnd` DATETIME NULL,
  `Status` VARCHAR(25) NOT NULL CHECK (`Status` IN ('Draft', 'Pending', 'Cooking', 'Ready', 'Served', 'Paid', 'Cancelled')),
  PRIMARY KEY (`OrderId`),
  CONSTRAINT `FK_OrderHeader_Customer` FOREIGN KEY (`CustomerId`) REFERENCES `Customer` (`CustomerId`),
  CONSTRAINT `FK_OrderHeader_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`),
  CONSTRAINT `FK_OrderHeader_RestaurantTable` FOREIGN KEY (`TableId`) REFERENCES `RestaurantTable` (`TableId`),
  CONSTRAINT `FK_OrderHeader_Reservation` FOREIGN KEY (`ReservationId`) REFERENCES `Reservation` (`ReservationId`),
  CHECK (
    (`OrderType` = 'DineIn' AND `TableId` IS NOT NULL)
    OR (`OrderType` = 'Takeaway' AND `TableId` IS NULL AND `ReservationId` IS NULL)
  ),
  UNIQUE KEY `UX_ReservationOrder` (`ReservationId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `OrderDetail` (
  `DetailId` INT NOT NULL AUTO_INCREMENT,
  `OrderId` INT NOT NULL,
  `MenuId` INT NOT NULL,
  `Quantity` INT NOT NULL CHECK (`Quantity` BETWEEN 1 AND 99),
  `UnitPrice` DECIMAL(14,0) NOT NULL CHECK (`UnitPrice` > 0),
  `Note` VARCHAR(200) NULL,
  PRIMARY KEY (`DetailId`),
  CONSTRAINT `FK_OrderDetail_OrderHeader` FOREIGN KEY (`OrderId`) REFERENCES `OrderHeader` (`OrderId`),
  CONSTRAINT `FK_OrderDetail_Menu` FOREIGN KEY (`MenuId`) REFERENCES `Menu` (`MenuId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `OrderStatusHistory` (
  `HistoryId` INT NOT NULL AUTO_INCREMENT,
  `OrderId` INT NOT NULL,
  `EmployeeId` INT NOT NULL,
  `Status` VARCHAR(25) NOT NULL CHECK (`Status` IN ('Draft', 'Pending', 'Cooking', 'Ready', 'Served', 'Paid', 'Cancelled')),
  `ChangedAt` DATETIME NOT NULL,
  PRIMARY KEY (`HistoryId`),
  CONSTRAINT `FK_OrderStatusHistory_OrderHeader` FOREIGN KEY (`OrderId`) REFERENCES `OrderHeader` (`OrderId`),
  CONSTRAINT `FK_OrderStatusHistory_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `PaymentMethod` (
  `MethodId` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(30) NOT NULL UNIQUE,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`MethodId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Payment` (
  `PaymentId` INT NOT NULL AUTO_INCREMENT,
  `OrderId` INT NOT NULL UNIQUE,
  `MethodId` INT NOT NULL,
  `EmployeeId` INT NOT NULL,
  `PaidAt` DATETIME NOT NULL,
  `Subtotal` DECIMAL(14,0) NOT NULL CHECK (`Subtotal` >= 0),
  `MemberDiscount` DECIMAL(14,0) NOT NULL CHECK (`MemberDiscount` >= 0),
  `VoucherDiscount` DECIMAL(14,0) NOT NULL CHECK (`VoucherDiscount` >= 0),
  `ServiceCharge` DECIMAL(14,0) NOT NULL CHECK (`ServiceCharge` >= 0),
  `Tax` DECIMAL(14,0) NOT NULL CHECK (`Tax` >= 0),
  `GrandTotal` DECIMAL(14,0) NOT NULL CHECK (`GrandTotal` >= 0),
  `PaidAmount` DECIMAL(14,0) NOT NULL CHECK (`PaidAmount` >= 0),
  `ChangeAmount` DECIMAL(14,0) NOT NULL CHECK (`ChangeAmount` >= 0),
  PRIMARY KEY (`PaymentId`),
  CONSTRAINT `FK_Payment_OrderHeader` FOREIGN KEY (`OrderId`) REFERENCES `OrderHeader` (`OrderId`),
  CONSTRAINT `FK_Payment_PaymentMethod` FOREIGN KEY (`MethodId`) REFERENCES `PaymentMethod` (`MethodId`),
  CONSTRAINT `FK_Payment_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`),
  CHECK (`PaidAmount` >= `GrandTotal` AND `ChangeAmount` = `PaidAmount` - `GrandTotal`),
  CHECK (`GrandTotal` = `Subtotal` - `MemberDiscount` - `VoucherDiscount` + `ServiceCharge` + `Tax`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Voucher` (
  `VoucherId` INT NOT NULL AUTO_INCREMENT,
  `Code` VARCHAR(30) NOT NULL UNIQUE,
  `DiscountType` VARCHAR(25) NOT NULL CHECK (`DiscountType` IN ('Percent', 'Fixed')),
  `DiscountValue` DECIMAL(14,0) NOT NULL CHECK (`DiscountValue` > 0),
  `MinSpend` DECIMAL(14,0) NOT NULL CHECK (`MinSpend` >= 0),
  `MaxDiscount` DECIMAL(14,0) NOT NULL CHECK (`MaxDiscount` > 0),
  `Quota` INT NOT NULL CHECK (`Quota` > 0),
  `ValidFrom` DATETIME NOT NULL,
  `ValidUntil` DATETIME NOT NULL,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`VoucherId`),
  CHECK (`ValidFrom` < `ValidUntil`),
  CHECK (`DiscountType` <> 'Percent' OR `DiscountValue` <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `VoucherUsage` (
  `UsageId` INT NOT NULL AUTO_INCREMENT,
  `VoucherId` INT NOT NULL,
  `OrderId` INT NOT NULL UNIQUE,
  `DiscountAmount` DECIMAL(14,0) NOT NULL CHECK (`DiscountAmount` > 0),
  `UsedAt` DATETIME NOT NULL,
  PRIMARY KEY (`UsageId`),
  CONSTRAINT `FK_VoucherUsage_Voucher` FOREIGN KEY (`VoucherId`) REFERENCES `Voucher` (`VoucherId`),
  CONSTRAINT `FK_VoucherUsage_OrderHeader` FOREIGN KEY (`OrderId`) REFERENCES `OrderHeader` (`OrderId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `PointHistory` (
  `PointHistoryId` INT NOT NULL AUTO_INCREMENT,
  `CustomerId` INT NOT NULL,
  `OrderId` INT NOT NULL UNIQUE,
  `Points` INT NOT NULL CHECK (`Points` > 0),
  `CreatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`PointHistoryId`),
  CONSTRAINT `FK_PointHistory_Customer` FOREIGN KEY (`CustomerId`) REFERENCES `Customer` (`CustomerId`),
  CONSTRAINT `FK_PointHistory_OrderHeader` FOREIGN KEY (`OrderId`) REFERENCES `OrderHeader` (`OrderId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Supplier` (
  `SupplierId` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(80) NOT NULL UNIQUE,
  `Phone` VARCHAR(20) NULL,
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`SupplierId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `Ingredient` (
  `IngredientId` INT NOT NULL AUTO_INCREMENT,
  `Name` VARCHAR(80) NOT NULL UNIQUE,
  `Unit` VARCHAR(20) NOT NULL,
  `Stock` DECIMAL(14,3) NOT NULL CHECK (`Stock` >= 0),
  `MinStock` DECIMAL(14,3) NOT NULL CHECK (`MinStock` >= 0),
  `IsActive` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`IngredientId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `RecipeDetail` (
  `RecipeId` INT NOT NULL AUTO_INCREMENT,
  `MenuId` INT NOT NULL,
  `IngredientId` INT NOT NULL,
  `Quantity` DECIMAL(14,3) NOT NULL CHECK (`Quantity` > 0),
  PRIMARY KEY (`RecipeId`),
  CONSTRAINT `FK_RecipeDetail_Menu` FOREIGN KEY (`MenuId`) REFERENCES `Menu` (`MenuId`),
  CONSTRAINT `FK_RecipeDetail_Ingredient` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredient` (`IngredientId`),
  UNIQUE KEY `UX_RecipeDetail_Menu_Ingredient` (`MenuId`, `IngredientId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `StockMovement` (
  `MovementId` INT NOT NULL AUTO_INCREMENT,
  `IngredientId` INT NOT NULL,
  `SupplierId` INT NULL,
  `OrderId` INT NULL,
  `EmployeeId` INT NOT NULL,
  `MovementType` VARCHAR(25) NOT NULL CHECK (`MovementType` IN ('In', 'Out', 'Consume')),
  `Quantity` DECIMAL(14,3) NOT NULL CHECK (`Quantity` > 0),
  `MovedAt` DATETIME NOT NULL,
  `Note` VARCHAR(200) NULL,
  PRIMARY KEY (`MovementId`),
  CONSTRAINT `FK_StockMovement_Ingredient` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredient` (`IngredientId`),
  CONSTRAINT `FK_StockMovement_Supplier` FOREIGN KEY (`SupplierId`) REFERENCES `Supplier` (`SupplierId`),
  CONSTRAINT `FK_StockMovement_OrderHeader` FOREIGN KEY (`OrderId`) REFERENCES `OrderHeader` (`OrderId`),
  CONSTRAINT `FK_StockMovement_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `AuditLog` (
  `AuditId` INT NOT NULL AUTO_INCREMENT,
  `EmployeeId` INT NOT NULL,
  `Action` VARCHAR(50) NOT NULL,
  `Entity` VARCHAR(40) NOT NULL,
  `EntityId` INT NULL,
  `CreatedAt` DATETIME NOT NULL,
  `Note` VARCHAR(200) NULL,
  PRIMARY KEY (`AuditId`),
  CONSTRAINT `FK_AuditLog_Employee` FOREIGN KEY (`EmployeeId`) REFERENCES `Employee` (`EmployeeId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX `IX_Reservation_TableTime`
  ON `Reservation` (`TableId`, `StartAt`, `EndAt`, `Status`);
CREATE INDEX `IX_Order_TableStatus`
  ON `OrderHeader` (`TableId`, `Status`);
CREATE INDEX `IX_Detail_Order`
  ON `OrderDetail` (`OrderId`);
CREATE INDEX `IX_VoucherUsage_Voucher`
  ON `VoucherUsage` (`VoucherId`);
