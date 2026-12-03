CREATE DATABASE ABC_Auto_Inventory;
USE ABC_Auto_Inventory;


-- t1
CREATE TABLE transactiontype (
  trxtype VARCHAR(5)  PRIMARY KEY,
  trxdesc VARCHAR(50) NOT NULL
);

CREATE TABLE supplier (
  supplierNo   INT AUTO_INCREMENT PRIMARY KEY,
  supplierName VARCHAR(50) NOT NULL
) AUTO_INCREMENT = 1000;

CREATE TABLE itemmaster (
  itemcode     VARCHAR(35) PRIMARY KEY,
  itemdesc     VARCHAR(60) NOT NULL,
  unit         VARCHAR(15),
  stockonhand  INT DEFAULT 0,
  stockonorder INT DEFAULT 0,
  stockblock   INT DEFAULT 0
);

CREATE TABLE productionorder (
  prodOrderNo    INT AUTO_INCREMENT PRIMARY KEY,
  orderDate      DATE NOT NULL,
  factoryID      VARCHAR(10),
  productionLine INT,
  orderStatus    VARCHAR(15) NOT NULL,
  itemcode       VARCHAR(35) NOT NULL,
  quantity       INT NOT NULL,
  createdby      VARCHAR(30),
  CONSTRAINT fk_prod_item FOREIGN KEY (itemcode) REFERENCES itemmaster(itemcode),
  CONSTRAINT chk_prod_status CHECK (orderStatus IN ('NEW','WIP','DELIVERED'))
) AUTO_INCREMENT = 300000;

CREATE TABLE replenishmentorder (
  repOrderNo   INT AUTO_INCREMENT PRIMARY KEY,
  orderDate    DATE NOT NULL,
  supplierNo   INT  NOT NULL,
  deliveryDate DATE,
  itemcode     VARCHAR(35) NOT NULL,
  quantity     INT NOT NULL,
  createdby    VARCHAR(30),
  CONSTRAINT fk_rep_supplier FOREIGN KEY (supplierNo) REFERENCES supplier(supplierNo),
  CONSTRAINT fk_rep_item     FOREIGN KEY (itemcode)   REFERENCES itemmaster(itemcode)
) AUTO_INCREMENT = 400000;

CREATE TABLE inventorytransaction (
  trxno     INT AUTO_INCREMENT PRIMARY KEY,
  trxtype   VARCHAR(5)  NOT NULL,
  trxrefno  INT,
  trxdate   DATE NOT NULL,
  itemcode  VARCHAR(35) NOT NULL,
  quantity  VARCHAR(35),
  createdby VARCHAR(30),
  CONSTRAINT fk_trx_type FOREIGN KEY (trxtype)  REFERENCES transactiontype(trxtype),
  CONSTRAINT fk_trx_item FOREIGN KEY (itemcode) REFERENCES itemmaster(itemcode)
) AUTO_INCREMENT = 100000;

-- t2
INSERT INTO transactiontype VALUES
('TRX1','Replenishment Order'),('TRX2','Production Order'),('TRX3','Stock Adjustment'),
('TRX4','Stock Issue'),('TRX5','Stock Return');

INSERT INTO supplier (supplierName) VALUES
('Auto Parts Supply Sdn Bhd'),('Mega Spare Trading'),('Prime Motor Distributor'),
('Sinar Auto Components'),('Bintang Engine Parts');

INSERT INTO itemmaster VALUES
('EC-100PV','Engine Coolant 100PV','bottle',500,100,20),
('EZ-02145','Brake Pad EZ 02145','set',300,50,10),
('OF-3300','Oil Filter 3300','piece',800,0,30),
('SP-4411','Spark Plug 4411','piece',1200,200,50),
('AB-9000','Air Bag Module 9000','piece',40,10,5),
('BT-1250','Car Battery 12V 50Ah','piece',150,30,0);

INSERT INTO productionorder (orderDate,factoryID,productionLine,orderStatus,itemcode,quantity,createdby) VALUES
('2016-10-01','FAC01',1,'NEW','EC-100PV',100,'Amir'),
('2016-10-05','FAC01',2,'WIP','EC-100PV',200,'Amir'),
('2016-10-10','FAC02',1,'DELIVERED','EZ-02145',150,'Bala'),
('2016-10-12','FAC02',3,'WIP','OF-3300',300,'Chong'),
('2016-10-15','FAC03',2,'NEW','SP-4411',250,'Chong');

INSERT INTO replenishmentorder (orderDate,supplierNo,deliveryDate,itemcode,quantity,createdby) VALUES
('2016-10-02',1000,'2016-10-09','EC-100PV',120,'Amir'),
('2016-10-05',1001,'2016-10-12','EC-100PV',400,'Bala'),
('2016-10-12',1002,'2016-10-19','EZ-02145',500,'Chong'),
('2016-10-18',1003,'2016-10-25','EZ-02145',100,'Amir'),
('2016-10-20',1004,'2016-10-27','SP-4411',250,'Bala'),
('2016-10-22',1003,'2016-10-29','EZ-02145',300,'Chong');

INSERT INTO inventorytransaction (trxtype,trxrefno,trxdate,itemcode,quantity,createdby) VALUES
('TRX1',400000,'2016-10-09','EC-100PV','120','Amir'),
('TRX1',400001,'2016-10-12','EC-100PV','400','Bala'),
('TRX1',400002,'2016-10-19','EZ-02145','500','Chong'),
('TRX1',400003,'2016-10-25','EZ-02145','100','Amir'),
('TRX1',400005,'2016-10-29','EZ-02145','300','Chong'),
('TRX2',300002,'2016-10-10','EZ-02145','150','Bala'),
('TRX2',300003,'2016-10-12','OF-3300','300','Chong'),
('TRX3',NULL,'2016-10-14','AB-9000','5','Amir');

-- t3.1
SELECT r.orderDate, r.itemcode, i.itemdesc, r.quantity
FROM replenishmentorder r
JOIN itemmaster i ON i.itemcode = r.itemcode
WHERE r.quantity > (SELECT AVG(p.quantity)
                    FROM productionorder p
                    WHERE p.itemcode = 'EC-100PV')
ORDER BY r.orderDate DESC;

-- t3.2
SELECT trxno, trxdate, trxrefno
FROM inventorytransaction
WHERE trxtype = 'TRX1'
  AND trxrefno NOT IN (SELECT repOrderNo
                       FROM replenishmentorder
                       WHERE supplierNo = 1003);
                       
-- t3.3
SELECT p.prodOrderNo, p.orderDate, i.itemdesc, p.factoryID, p.orderStatus, p.quantity
FROM productionorder p
JOIN itemmaster i ON i.itemcode = p.itemcode
WHERE p.orderDate IN (SELECT r.orderDate
                      FROM replenishmentorder r
                      WHERE r.quantity = (SELECT MAX(quantity)
                                          FROM replenishmentorder));
					
-- t3.4
SELECT r.repOrderNo, r.orderDate, r.itemcode, i.itemdesc, r.quantity
FROM replenishmentorder r
JOIN itemmaster i ON i.itemcode = r.itemcode
WHERE r.quantity > (SELECT AVG(quantity)
                    FROM replenishmentorder
                    WHERE itemcode = 'EZ-02145')
  AND EXISTS (SELECT 1
              FROM inventorytransaction t
              WHERE t.trxrefno = r.repOrderNo
                AND t.trxtype = 'TRX1');
                
-- t3.5
SELECT t.trxno, t.trxdate, t.itemcode, t.quantity
FROM inventorytransaction t
WHERE NOT EXISTS (SELECT 1
                  FROM replenishmentorder r
                  WHERE r.itemcode = t.itemcode);
