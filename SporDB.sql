CREATE DATABASE SporDB
go

USE SporDB
go

CREATE TABLE takimlar(
	takimNo int primary key identity(1,1),
	takimAdi varchar(30),
	sporcuSayisi int
)

CREATE TABLE sporcular(
	sporcuNo int primary key identity(1,1),
	ad varchar(30),
	soyad varchar(30),
	takimNo int references takimlar(takimNo)
)
go

CREATE PROCEDURE sporcuEkle
	@ad varchar(30),
	@soyad varchar(30),
	@takim int
AS
BEGIN
	INSERT INTO sporcular VALUES (@ad,@soyad,@takim);
END
go

CREATE TRIGGER yeni_sporcu ON sporcular
AFTER INSERT
AS
	DECLARE @takim int
	SELECT @takim = takimNo from inserted
	UPDATE takimlar 
	SET sporcuSayisi = sporcuSayisi + 1 
	WHERE takimlar.takimNo = @takim;
go

CREATE FUNCTION takimBul(@ad varchar(30),@soyad varchar(30))
RETURNS varchar(30) 
AS
BEGIN
  DECLARE @t_adi varchar(30)
  SET @t_adi = (SELECT takimAdi from takimlar where takimNo = 
                 (SELECT takimNo from sporcular where ad=@ad and soyad=@soyad)) 
RETURN(@t_adi)
END
go

INSERT INTO takimlar VALUES('Galatasaray',0);
INSERT INTO takimlar VALUES('Beþiktaþ',0);
INSERT INTO takimlar VALUES('Fenerbahçe',0);

exec sporcuEkle 'Rýza','Çalýmbay',2
exec sporcuEkle 'Tanju','Çolak',3
exec sporcuEkle 'Rýdvan','Dilmen',3

SELECT Takým = dbo.takimbul('Tanju','Çolak')

CREATE TABLE transferler(
	sporcuNo int,
	eskiTakimi int,
	yeniTakimi int
)
go

CREATE TRIGGER yeni_transfer ON transferler
AFTER INSERT
AS
	DECLARE @eskiTakim int
	DECLARE @yeniTakim int
	DECLARE @sporcu int

	SELECT @eskiTakim = eskiTakimi, @yeniTakim = yenitakimi, @sporcu = sporcuNo from inserted

	UPDATE takimlar 
	SET sporcuSayisi = sporcuSayisi + 1 
	WHERE takimlar.takimNo = @yeniTakim

	UPDATE takimlar 
	SET sporcuSayisi = sporcuSayisi - 1 
	WHERE takimlar.takimNo = @eskiTakim

	UPDATE sporcular 
	SET takimNo = @yeniTakim 
	WHERE sporcular.sporcuNo = @sporcu
go

INSERT INTO transferler VALUES(1,3,1)
go