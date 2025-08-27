--פונקציות, טריגרים, סמן, פרוצדורות וכו

--פונקציה שמקבלת קוד הזמנה ומחזירה סכום לתשלום אחרי הנחה אם קיימת
create function [sum](@OrderId int)
returns int
as
begin
declare @sum int
set @sum=0
select @sum=[Num_Participants]*[Price_for_Portion]+[Num_Waiters]*[Price_for_Waiters]+[Hall_Price]
from [dbo].[Halls]h join [dbo].[Order_Event]oe
on h.Hall_id=oe.Hall_id
join [dbo].[Catering]c
on oe.Catering_id=c.Catering_id
where oe.Order_id=@OrderId
--הנחה למי שעושה ארוע פעם שניה ומעלה באותו אולם באותה שנה
if
( exists (select  * from
(select *
from [dbo].[Order_Event]oe
where oe.Order_id=@OrderId)t join [dbo].[Order_Event]oe
on t.Family_id=oe.Family_id and
t.Hall_id=oe.Hall_id and t.Order_id!=oe.Order_id and datediff(yy,oe.Event_Date,t.Event_Date)<1))
 return @sum*0.9
 return @sum
end

--שימוש בפונקציה
print dbo.[sum](10)

--פרוצדורה שמקבלת נתונים ומכניסה אותם לטבלת תשלומים
create procedure p_insert__payment @oId int, @index int, @sum int, @num_p int
as
insert into [dbo].[Payment]
values(@oId,DATEADD(mm,@index,getdate()),@sum/@num_p,0)

--פונקציה שבודקת אם האולם פנוי בתאריך המוזמן
alter function f_checkEmpty
(@date date, @h_id int, @o_id int)
returns bit
as
begin
declare @check bit
if @h_id in(
select h.Hall_id from [dbo].[Halls]h
except
select oe.Hall_id from [dbo].[Order_Event]oe
where oe.Event_Date=@date and @o_id!=[Order_id])
set @check=1
else
set @check=0
return @check
end

--שימוש בפונקציה
print [dbo].[f_checkEmpty]('2025-03-10', 4,3)

--מעודכן!!!!!!!!!!!!!!!!!
--טריגר שבודק בעת הזמנת ארוע שהאולם לא תפוס בתאריך המבוקש ומעדכן טבלת תשלומים (משתמש בשתי הפונקציות הנ"ל 
alter trigger t_payment
on[dbo].[Order_Event]
for insert
as
begin
declare @sum int ,@date date, @h_id int, @o_id int ,@num_p int
select @o_id=[Order_id] from inserted
select @num_p=Num_payments from inserted
select @date =[Event_Date] from inserted
select @h_id=[Hall_id] from inserted
select @o_id=[Order_id] from inserted
if dbo.f_checkEmpty(@date, @h_id, @o_id)=0
begin
print 'האולם בתאריך זה תפוס'
rollback
end
else
set @sum=dbo.[sum](@o_id)
declare @index int
set @index=1
while @index<=@num_p
begin
exec dbo.p_insert__payment @o_id, @index , @sum , @num_p 
set @index=@index+1
end
print 'ההזמנה התקבלה בהצלחה'
end

--שימוש בטריגר
insert into[dbo].[Order_Event]
values(4,150,3,2,3,getdate(),'2024-08-14',1,3)

--ויו שמראה לכל אולם את ההזמנות שלו (גם אם אין הזמנות(
create view v_event_in_halls
as
select [Hall_Name],[Order_id],[Event_Name],[Num_Participants],[Family_Name],[Event_Date],[Catering_Name],[dbo].[sum]([Order_id]) as 'Sum',
case
when [Event_Name] is null then 'באולם זה אין ארועים'
end as 'details'
from [dbo].[Event_Owners]eo  join [dbo].[Order_Event]oe on oe.Family_id=eo.Family_id join [dbo].[Events]e
on e.Event_id=oe.Event_Type  full join [dbo].[Halls]h on h.Hall_id=oe.Hall_id left join [dbo].[Catering]c  on c.Catering_id=oe.Catering_id

--שאילתא להראות את כל הפרטים מסודרים לפי אולם עפ"י הא"ב מתוך  הויו
select *
from v_event_in_halls
order by [Hall_Name]

--כל הפרטים אודות הארוע הקרוב ביותר (מתוך הויו)
select top  1 *
from v_event_in_halls
where [Event_Date] is not null and [Event_Date]>=getdate()
order by [Event_Date]

--פונקציה שמחזירה את כל האולמות, מס' הפל', והמחיר של האולמות שפנויים בתאריך שהתקבל
create function f_available_hall
(@date date)
returns table
as
return(
select [Hall_Name],[Phone],[Hall_Price] 
from [dbo].[Halls]
where [Hall_id] not in(
select [Hall_id]
from[dbo].[Order_Event]
where [Event_Date]=@date))

--שימוש בפונקציה הנ"ל
select *
from dbo.f_available_hall('2024-09-14')

--פרוצדורה שמקבלת קוד תשלום וסכום
--אם הסכום מספיק- היא משנה אותו ל'שולם' ומפחיתה מהסכום את הסכום ששולם
--אם לא מספיק- מדפיסה על כך הודעה וכמה נשאר
--הפרוצדורה מחזירה מהו הסכום שנשאר לאחר התשלום

alter procedure p_cursor @p_id int, @price int
as
declare @ans int
set @ans=@price
if exists(
select [Payment_id],[Is_Payed],[Amount] from[dbo].[Payment]
where [Is_Payed]=0 and [Amount]<=@price and [Payment_id]=@p_id)
begin
declare @ans2 int
set @ans2=(select [Amount] from[dbo].[Payment] where @p_id=[Payment_id])
set @ans=@price-@ans2
update [dbo].[Payment]
set [Is_Payed]=1--,[Amount]=0
where [Payment_id]=@p_id end
else if exists(
select [Payment_id],[Is_Payed],[Amount] from[dbo].[Payment]
where [Is_Payed]=0  and [Payment_id]=@p_id) and @price>0
begin
print 'נשאר לך סכום בסך: '+ cast(@ans as nvarchar(10))+' שלא הספיק לתשלום הבא'
return 0
end
return @ans

--סמן שעובר על כל התשלומים לפי תאריך הפרעון הקרוב ביותר של המשפחה שהתקבלה 
--ומעדכן ע"י הפרוצדורה הנ"ל את טבלת התשלומים ל'שולם' כל עוד הסכום ששילמו מספיק לכך
--כשהסכום לא מספיק לתשלום הבא- מודפסת הודעה על העודף שנשאר

declare @f_id int, @price int
set @price=100000
set @f_id=3
declare @is_p bit,@amount int, @p_id int
declare c1 cursor for
select [Payment_id]
from [dbo].[Order_Event]oe join[dbo].[Payment]p
on oe.Order_id=p.Event_id
where oe.Family_id=@f_id
order by [Pay_Date]
open c1
fetch next from c1 into  @p_id
while @@FETCH_STATUS=0 and @price>0
begin
exec @price= [dbo].[p_cursor] @p_id, @price
fetch next from c1 into @p_id
end
close c1
deallocate c1

-- שאילתא שמראה את שני האולמות עם הכי הרבה רווחים מתחילת השנה הנוכחית ואת סכום ההכנסות
select [Hall_Name],sum([Hall_Price]) as sum_profit from [dbo].[Halls]h  join [dbo].[Order_Event]oe on h.Hall_id=oe.Hall_id where h.Hall_id in(
select  Hall_id from (
select h.Hall_id, row_number()over ( order by sum([Hall_Price])) as 'rn'
from [dbo].[Halls]h join [dbo].[Order_Event]oe
on h.Hall_id=oe.Hall_id
where datepart(yy,oe.Event_Date)=datepart(yy, getdate())
group by h.Hall_id,h.[Hall_id])t
where rn<3)
group by [Hall_Name]
having sum([Hall_Price])>0


--טריגר בעת עדכון עיר לאולם שהופך את הכתובת ל:'לא ידוע' אם העיר השתנתה ומדפיס על כך הודעה
alter trigger t_update
on [dbo].[Halls]
for update
as
begin
if (update([City]))
begin
declare @c1 varchar(20)
declare @c2 varchar(20)
declare @id varchar
select @c1=[City] from inserted
select @c2=[City] from deleted
select @id=[Hall_id] from deleted
if @c1 not like @c2
begin
update [dbo].[Halls]
set [Adress]=N'לא ידוע'
where @id=[Hall_id]
print 'יש לעדכן כתובת!  כרגע הכתובת במצב "לא ידוע"'
end end
end

--שימוש בטריגר
update [dbo].[Halls]
set [City]='קרית ספר'
where [Hall_id]=5


--הצגת בעלי השמחה שמחיר למשתתף בארוע גבוה מהממוצע 
--שוה לבוא, כנראה הארוע יהיה סטייליסטי במיוחד😊
select distinct[Family_Name] from [dbo].[v_event_in_halls]
where [Sum]/[Num_Participants]>(
select avg([Sum]/[Num_Participants])
from dbo.v_event_in_halls
where [Order_id] is not null)
