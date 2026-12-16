create database kainatDB
go

use kainatDB
go

Create table yildiz(
  yildizNo int primary key identity(1,1),
  yildizAdi nvarchar(50) NOT NULL,
  gezegenSayisi int
)

Create table gezegen(
  gezegenNo int primary key identity(1,1), 
  gezegenAdi nvarchar(50) NOT NULL,
  guneseUzaklik int NOT NULL,
  gerekenDk int,
  yildizNo int references yildiz(yildizNo)
)
go

INSERT INTO yildiz VALUES('Canis Majoris',0)
INSERT INTO yildiz VALUES('betelgeuse',0)
INSERT INTO yildiz VALUES('güneþ',0)
go

Create procedure gezegenEkle
@gezegenAdi nvarchar(50),
@guneseUzaklik int,
@yildizNo int
AS
BEGIN
	DECLARE @sonuc int = @guneseUzaklik / 300000 / 60
	INSERT INTO gezegen VALUES (@gezegenAdi,@guneseUzaklik,@sonuc,@yildizNo);
END
go

Create trigger sayiArttir ON gezegen
AFTER INSERT
AS
	DECLARE @yildizNo int
	SELECT @yildizNo = yildizNo from inserted
	UPDATE yildiz 
	SET gezegenSayisi = gezegenSayisi + 1 
	WHERE yildiz.yildizNo = @yildizNo
go

CREATE FUNCTION yildizNoVer(@yildizAdi nvarchar(50))
RETURNS int 
AS
BEGIN
  DECLARE @sonuc int
  SET @sonuc = (SELECT yildizNo from yildiz where yildizAdi = @yildizAdi) 
RETURN(@sonuc)
END
go

declare @yildizNo int 
select @yildizNo = dbo.yildizNoVer('güneþ')
exec gezegenEkle 'Merkür',46000000,@yildizNo
exec gezegenEkle 'Venüs',107000000,@yildizNo
exec gezegenEkle 'Dünya',147000000,@yildizNo
exec gezegenEkle 'Mars',205000000,@yildizNo