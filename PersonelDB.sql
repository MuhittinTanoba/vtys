create database PersonelDB
go

use PersonelDB
go

CREATE TABLE Bolumler(
	BolumNo numeric(2) PRIMARY KEY,
	BolumAdi varchar(20) NOT NULL,
	Sehir varchar(20) 
)

CREATE TABLE Personel(
	PerNo numeric CONSTRAINT pk_Personel PRIMARY KEY,
	Ad varchar(10) CONSTRAINT nn_Ad NOT NULL, 
	Soyad varchar(10) CONSTRAINT nn_Soyad NOT NULL
	CONSTRAINT upper_Soyad CHECK(Soyad=UPPER(Soyad)),
	Gorev VARCHAR(9),
	Yonetici numeric CONSTRAINT fk_yonetici 		
	REFERENCES Personel(PerNo),
	BaslamaTarihi DATE DEFAULT getdate(),
	Maas numeric(10,2) CONSTRAINT ck_Maas CHECK(Maas>900),
	Komisyon numeric(9,0) DEFAULT NULL,
	BolumNo numeric(2) CONSTRAINT nn_BolumNo NOT NULL
	CONSTRAINT fk_BolumNo REFERENCES Bolumler(BolumNo) 
)
GO

----- T-SQL -----

ALTER PROCEDURE HerkeseKomisyonVer 
AS BEGIN
	DECLARE @PerNo numeric;
	DECLARE @Maas numeric(10,2);
	DECLARE @Komisyon numeric(9);
	DECLARE Maaslar2 CURSOR FOR SELECT PerNo, Maas FROM Personel;
	OPEN Maaslar2
	FETCH NEXT FROM Maaslar2 INTO @PerNo, @Maas
	WHILE @@FETCH_STATUS = 0
	BEGIN
		if(@Maas > 7000) set @Komisyon = 1000
		else set @Komisyon = 500
		UPDATE Personel SET Komisyon = @Komisyon 
		WHERE PerNo = @PerNo;
		FETCH NEXT FROM Maaslar2 INTO @PerNo, @Maas
	END
	CLOSE Maaslar2
END
GO

--exec HerkeseKomisyonVer;
--select * from Personel;

CREATE FUNCTION NetMaasHesapla (@Maas numeric(10,2))
RETURNS numeric(10,2)
AS BEGIN
	DECLARE @Result numeric(10,2)
	if (@Maas > 5000) 
		set @Result = @Maas*0.80
	else 
		set @Result = @Maas*0.85
	RETURN @Result
END
GO

--Select PerNo, Maas AS [Bürüt Maaş], 
--       dbo.NetMaasHesapla(Maas) AS [Net Maaş]
--From Personel;

ALTER TABLE Personel
ADD guncelleme_tarihi date
GO

CREATE TRIGGER dbo.denemeTrig 
ON  dbo.Personel 
AFTER UPDATE
AS 
	UPDATE Personel 
	SET guncelleme_tarihi = GETDATE() 
	FROM inserted 
	WHERE inserted.PerNo = Personel.PerNo
GO