create database KitapciDB
go

use KitapciDB
go

Create table tur(
  Id int primary key identity(1,1),
  Ad nvarchar(50) NOT NULL,
  KitapSayisi int
)

Create table yazar(
  Id int primary key identity(1,1), 
  Ad nvarchar(50) NOT NULL,
  Soyad nvarchar(50) NOT NULL
)

Create table kitap(
  Id int primary key identity(1,1), 
  Ad nvarchar(50) NOT NULL,
  YazarId int,
  TurId int
)
go

INSERT INTO tur VALUES('Fantastik',0)
INSERT INTO tur VALUES('Bilim Kurgu',0)
INSERT INTO tur VALUES('Macera',0)
INSERT INTO tur VALUES('Psikolojik',0)

INSERT INTO yazar VALUES('Dan','Brown')
INSERT INTO yazar VALUES('A','Asimov')
INSERT INTO yazar VALUES('Orhan','Pamuk')

INSERT INTO kitap VALUES('Ben Robot',2,2)
INSERT INTO kitap VALUES('Da Vinci Þifresi',1,3)
INSERT INTO kitap VALUES('Masumiyet Müzesi',3,4)
INSERT INTO kitap VALUES('Dijital Kale',1,3)

go

CREATE PROCEDURE kitapEkle
	@Ad varchar(30),
	@YazarId int,
	@TurId int
AS
BEGIN
	INSERT INTO kitap VALUES (@Ad,@YazarId,@TurId);
END
go


Create trigger kSay ON kitap
AFTER INSERT
AS
	DECLARE @sayi int
	SELECT @sayi = TurId from inserted
	UPDATE tur 
	SET KitapSayisi = KitapSayisi + 1 
	WHERE tur.Id = @sayi
go

CREATE FUNCTION turBul(@ad varchar(30))
RETURNS varchar(30) 
AS
BEGIN
  DECLARE @t_Id int
  SET @t_Id = (SELECT Id from tur where Id = 
                 (SELECT TurId from kitap where Ad=@ad)) 
RETURN(@t_Id)
END
go	
	
create trigger trg_Guncelle on tur
after update
as begin
if(exists(select * from inserted,deleted where inserted.Ad!=deleted.Ad))
begin
raiserror('Kitap Türleri Güncellenemez.',1,1)
rollback transaction
end
end


declare @tNo int 
select @tNo = dbo.turBul('Ben Robot')
select * from kitap where TurId=@tNo