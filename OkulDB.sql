create database OkulDB
go

use OkulDB
go

----- TABLOLARI YARATMA -----
create table Hocalar(
	HocaNo int primary key identity(10,10),
	Adý varchar(20) not null,
	Soyadý varchar(20) not null,
	Unvaný varchar
)
go

create table Dersler(
	DersKodu char(6) primary key,
	DersAdý varchar(50) constraint nn_DersAdý not null,
	Kredisi numeric(2,1) not null,
	Hocasý int references Hocalar(HocaNo) -- sütun kýsýtlamasý ile iliþki
)
go

create table Öðrenciler(
	ÖðrenciNo numeric(10) primary key,
	Adý varchar(20) not null,
	Soyadý varchar(20) not null,
	[Doðum Tarihi] date,
	Telefon varchar(15),
	Adres varchar(100),
	GNO numeric(5,2)
)
go

create table Notlar(
	Öðrenci numeric(10),
	Ders char(6),
	DersYýlý char(9),
	Vize numeric(3) check (vize<=100 and vize>=0),
	Final numeric(3) check (final<=100 and final>=0),
	CONSTRAINT pk_notlar primary key(Öðrenci, Ders, DersYýlý) -- tablo kýsýtlamasý ile PK
)
go

----- TABLO YARATILDIKTAN SONRA ÝLÝÞKÝ EKLEME -----
alter table Notlar 
add constraint fk_Notlar_Öðreniler 
foreign key(Öðrenci)
references Öðrenciler(ÖðrenciNo)
go

alter table Notlar 
add constraint fk_Notlar_Dersler 
foreign key(Ders)
references Dersler(DersKodu)
go

----- Dönem Not Ortalamasý Fonksiyonu -----
create function DNO(@OgrNo int, @DYili varchar(9))
returns int
as begin
  DECLARE @sonuc numeric(5,2)
  select @sonuc = AVG(vize*0.3 + final*0.7) 
  from notlar 
  where Öðrenci = @OgrNo and DersYýlý = @DYili
  return @sonuc
end
go

----- Genel Not Ortalamasý Fonksiyonu -----
create function GNO(@OgrNo int)
returns numeric(5,2)
as begin
  DECLARE @sonuc int
  select @sonuc = AVG(vize*0.3 + final*0.7) 
  from notlar 
  where Öðrenci = @OgrNo 
  RETURN @sonuc
end
go

----- Hoca ekleme prosedürü -----
create procedure HocaEkle
	@ad varchar(20),
	@soyad varchar(20),
	@unvan varchar(10)
as begin
	insert into Hocalar values(@ad, @soyad, @unvan)
end
go

----- Notlara ekleme olunca tetiklenen Öðrenciler üzerinde GNO güncellemesi -----
create trigger GNO_güncelle
on Notlar
after insert
as begin
	DECLARE @OgrNo int
	SELECT @OgrNo = Öðrenci from inserted
	UPDATE Öðrenciler 
	SET GNO = dbo.GNO(@OgrNo) 
	WHERE ÖðrenciNo = @OgrNo
end
go

----- Instead of Delete (begin-end olmadan da yazýlabilir) -----
CREATE TRIGGER dbo.DerslerDelete 
ON  dbo.Dersler 
INSTEAD OF DELETE
AS 
	Print 'Silme iþlemi þu anda kapalý' --istemciye bu mesaj gider

----- tetikleyiciyi deneme -----
enable trigger DerslerDelete on Dersler
go
delete from Dersler where DersKodu like '%m%' 
go
select * from Dersler