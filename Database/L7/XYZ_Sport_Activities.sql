CREATE DATABASE XYZ_Sport;
USE XYZ_Sport;


-- ACT1 T2
CREATE TABLE salesman(
salesmanID VARCHAR (10) PRIMARY KEY,
salesmanName VARCHAR (50) NOT NULL);

CREATE TABLE postcode(
postcode CHAR(5) PRIMARY KEY,
city VARCHAR(30) NOT NULL,
state VARCHAR(30) NOT NULL);

CREATE TABLE customer(
custCode VARCHAR(10) PRIMARY KEY,
custName VARCHAR(50) NOT NULL,
address VARCHAR(100),
postcode CHAR(5),
hpTel VARCHAR(15),
email VARCHAR(50),
salesmanID VARCHAR (10) NOT NULL,
 CONSTRAINT fk_cust_postcode FOREIGN KEY (postcode) REFERENCES postcode (postcode),
 CONSTRAINT fk_cust_salesman FOREIGN KEY (salesmanID)REFERENCES salesman(salesmanID));
 
 CREATE TABLE item(
 itemCode VARCHAR(15) PRIMARY KEY,
 itemDesc VARCHAR(60) NOT NULL,
 unit VARCHAR (15) NOT NULL,
 sellingPrice DECIMAL (10,2) NOT NULL,
 CONSTRAINT chk_item_price CHECK (sellingPrice>0));
 
 CREATE TABLE orders (
 orderNo INT AUTO_INCREMENT PRIMARY KEY ,
 orderType VARCHAR(20) NOT NULL,
 orderDate DATE NOT NULL,
 deliveryDate DATE NOT NULL,
 custCode VARCHAR (10) NOT NULL,
 CONSTRAINT fk_ord_cust FOREIGN KEY (custCode) REFERENCES customer(custCode),
 CONSTRAINT chk_ordtype CHECK (orderType IN ('Company Order','Individual Order')),
 CONSTRAINT chk_delivery CHECK (deliveryDate >= orderDate)
 )AUTO_INCREMENT=1000001;
 
 CREATE TABLE order_item(
 orderNo INT,
 itemCode VARCHAR(15),
 orderqty INT NOT NULL,
 amount DECIMAL (12,2) NOT NULL,
 PRIMARY KEY (orderNo,itemCode),
 CONSTRAINT fk_oi_order FOREIGN KEY(orderNo)REFERENCES orders(orderNo),
 CONSTRAINT fk_oi_item FOREIGN KEY (itemCode) REFERENCES item(itemCode),
 CONSTRAINT chk_oi_qty CHECK (orderQty>0));
 
-- ACT1 T3
INSERT INTO salesman VALUES
('SLS100','Siti Aminah'),('SLS200','Abdullah Razali'),('SLS300','Kumar Raj'),
('SLS400','Lim Wei'),('SLS500','Nurul Huda');

INSERT INTO postcode VALUES
('41200','Shah Alam','Selangor'),('20400','Kuala Terengganu','Terengganu'),
('50450','Kuala Lumpur','WP Kuala Lumpur'),('80000','Johor Bahru','Johor'),
('10200','George Town','Penang'),('21030','Kuala Nerus','Terengganu');

INSERT INTO customer VALUES
('CS21578','Hakim Adlin','No. 12, Lorong Kenari 1AU/5, Seksyen 7','41200','0133873030','hakim@gmail.com','SLS200'),
('CS30120','Aisyah Rahman','No. 5, Jalan Sultan Mahmud','20400','0119876543','aisyah@gmail.com','SLS100'),
('CS30287','Tan Mei Ling','No. 88, Jalan Ampang','50450','0123344556','meiling@gmail.com','SLS300'),
('CS30345','Ravi Chandran','No. 21, Taman Molek','80000','0167788990','ravi@gmail.com','SLS400'),
('CS30456','Farah Zainal','No. 3, Lebuh Chulia','10200','0145566778','farah@gmail.com','SLS500'),
('CS30567','Zulkifli Omar','No. 9, Kampung Gong Badak','21030','0192233445','zul@gmail.com','SLS200');

INSERT INTO item VALUES
('BL-2010','Lining B2010 Racket','piece',200.00),
('YN-20','Yonex - Carbonex 20 Racket','piece',220.00),
('Nike-101','Dwi Layer Running Shoes','pair',180.00),
('AD-55','Adidas Football Size 5','piece',95.00),
('MK-12','Mikasa Volleyball','piece',120.00),
('SP-77','Sport Water Bottle','piece',15.00),
('TN-88','Tennis Ball','piece',8.00);

INSERT INTO orders VALUES
(1000021,'Company Order','2016-10-10','2016-10-17','CS21578'),
(1000022,'Company Order','2016-10-12','2016-10-20','CS30120'),
(1000023,'Individual Order','2016-10-15','2016-10-18','CS30287'),
(1000024,'Company Order','2016-10-18','2016-10-30','CS30345'),
(1000025,'Company Order','2016-10-20','2016-10-28','CS30456'),
(1000026,'Individual Order','2016-10-22','2016-10-25','CS30120');

INSERT INTO order_item VALUES
(1000021,'BL-2010',10,2000.00),(1000021,'YN-20',10,2200.00),
(1000022,'Nike-101',20,3600.00),(1000022,'AD-55',30,2850.00),
(1000023,'MK-12',5,600.00),(1000023,'SP-77',10,150.00),
(1000024,'BL-2010',25,5000.00),(1000024,'MK-12',10,1200.00),
(1000025,'YN-20',30,6600.00),
(1000026,'SP-77',20,300.00);

-- ACT2 Q1
SELECT c.custName, o.orderNo, oi.amount AS orderAmount
FROM customer c
JOIN orders o      ON o.custCode = c.custCode
JOIN order_item oi ON oi.orderNo = o.orderNo
WHERE oi.amount > (SELECT AVG(amount) FROM order_item)
ORDER BY c.custName;

-- ACT2 Q2
SELECT oi.orderNo, oi.itemCode, i.itemDesc, oi.amount
FROM order_item oi
JOIN item i ON i.itemCode = oi.itemCode
WHERE oi.orderNo IN (SELECT orderNo FROM orders WHERE custCode = 'CS30120');

-- ACT2 Q3
SELECT c.custCode, c.custName
FROM customer c
WHERE NOT EXISTS (SELECT 1 FROM orders o JOIN order_item oi ON oi.orderNo = o.orderNo
                  WHERE o.custCode = c.custCode AND oi.itemCode = 'Nike-101')
ORDER BY c.custCode;

-- ACT2 Q4
SELECT o.orderNo, o.orderDate, o.custCode, SUM(oi.amount) AS TotalSalesAmount
FROM orders o
JOIN order_item oi ON oi.orderNo = o.orderNo
WHERE o.orderType = 'Company Order'
GROUP BY o.orderNo, o.orderDate, o.custCode
HAVING SUM(oi.amount) > ALL (SELECT SUM(oi2.Amount) FROM orders o2 JOIN order_item oi2 ON oi2.orderNo = o2.orderNo
                             WHERE o2.custCode = 'CS21578' GROUP BY o2.orderNo);
                             
-- ACT2 Q5
SELECT DISTINCT s.salesmanID, s.salesmanName
FROM salesman s
JOIN customer c ON c.salesmanID = s.salesmanID
JOIN orders o   ON o.custCode = c.custCode
WHERE o.deliveryDate < ANY (SELECT deliveryDate FROM orders WHERE custCode = 'CS30287');

-- ACT2 Q6
SELECT itemCode, itemDesc
FROM item
WHERE itemCode NOT IN (SELECT oi.itemCode FROM order_item oi
JOIN orders o ON o.orderNo = oi.orderNo WHERE o.custCode IN ('CS21578','CS30120'));
