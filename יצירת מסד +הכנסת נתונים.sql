create database Silver_Halls
--drop database Silver_Halls
use Silver_Halls
create table Halls
(
Hall_id int primary key identity not null,
Hall_Name varchar(20)not null,
City nvarchar(20),
Adress nvarchar(20),
NumMin_Seats int not null,
NumMax_Seats int not null,
Hall_Price int not null,
Phone varchar(10),
check(NumMax_Seats>NumMin_Seats)
)
create table Event_Owners
(
Family_id int primary key identity not null,
Family_Name varchar(20),
Family_Fhone_1 varchar(10) not null,
Family_Fhone_2 varchar(10)
)
create table [Events]
(
Event_id int primary key identity not null,
Event_Name varchar(20) not null
)
create table Catering
(
Catering_id int primary key identity not null,
Catering_Name varchar(20),
Kashrus varchar(20),
Price_for_Waiters int not null,
Price_for_Portion int not null
)
create table Order_Event
(
Order_id int primary key identity not null,
Event_Type int foreign key references [Events] not null,
Num_Participants int not null,
Num_Waiters int default(2) ,
Hall_id int Foreign key references Halls not null,
Family_id int Foreign key references Event_Owners not null,
Order_Date date,
Event_Date date not null,
Catering_id int foreign key references Catering not null,
Num_Payments int default(3) not null,
check (Event_Date>Order_Date)
)
create table Payment
(
Payment_id int primary key identity not null,
Event_id int foreign key references Order_Event not null,
Pay_Date date not null,
Amount int not null,
Is_Payed bit default(0) not null,
)
-----------------------------------
insert into [dbo].[Event_Owners]
values(N'ישראלי', N'0534100463', N'025861111'),
(N'לבנון', N'0583267876', N'025860480'),
(N'קלירס', N'0548493134', N'025837789'),
(N'רוברטס', N'0548578621', N'025005000'),
(N'ברמן', N'0534172676', N'025879277')

insert into [dbo].[Events]
values ('חתונה'),
('ארוסין'),
('שבע ברכות'),
('ברית'),
('פדיון'),
('בר מצוה'),
('בת מצוה'),
('מסיבה'),
('אחר')

insert into [dbo].[Halls]
values('שוהם','נתניה','החצב 26',40,120,1500,'0556782121'),
('ברקת','רכסים','הכלניות 22',50,100,850,'0772522421'),
('יהלום','חיפה','הסביון 49',80,200,1200,'0556783253'),
('ספיר','בני ברק','הורדים 31',100,450,2000,'0548566254'),
('תרשיש','עפולה','הרקפת 5',30,100,750,'043456651'),
('לשם','ירושלים','השושנים 152',150,650,4200,'0533145425')

insert into [dbo].[Catering]
values
('מטעמים','בד"ץ עד"ח',200,150),
('להתענג','בד"ץ עד"ח',175,160),
('אוכל מבית טוב','שארית ישראל',180,140),
('דלישס','הרב רובין',210,130),
('השף','הרב מחפוד',200,100)

insert into[dbo].[Order_Event]
values
(5,150,4,2,1,GETDATE(),'2024-07-10',3,2),
(3,200,2,1,4,GETDATE(),'2024-12-28',5,5),
(2,300,5,2,3,'2023-09-14','2024-04-20',1,3),
(1,400,3,3,2,'2024-01-01','2024-05-22',4,4),
(5,120,3,5,1,'2024-03-01','2024-03-10',3,1)