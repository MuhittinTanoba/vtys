--- SQL Örneği

--- Önceki veritabanımızı varsa siliyoruz.

USE master; 
DROP DATABASE IF EXISTS otopark;
go

-- Yeni veritabani olusturuyoruz.
CREATE DATABASE otopark;
go

--Olusturdugumuz veri tabanini kullaniyoruz.
USE otopark;
go
-- Veritananinda gerekli tabloları oluşturuyoruz.
CREATE TABLE sahipler (
    sahip_id INT IDENTITY(1,1) PRIMARY KEY,
    ad_soyad VARCHAR(255),
    telefon VARCHAR(255),
    aracsayisi INT DEFAULT 0
);

CREATE TABLE araclar (
    arac_id INT IDENTITY(1,1) PRIMARY KEY,
    arac_plaka VARCHAR(255),
    sahip_id INT,
    FOREIGN KEY (sahip_id) REFERENCES sahipler (sahip_id)
);

CREATE TABLE giris_cikislar (
    giris_cikis_id INT IDENTITY(1,1) PRIMARY KEY,
    arac_id INT,
    giris_zamani DATETIME,
    cikis_zamani DATETIME,
    FOREIGN KEY (arac_id) REFERENCES araclar (arac_id)
);

/*
Burada CREATE TABLE komutundan sonra tablolarda nasıl değişiklik yapılır
örneğini görebilirsiniz.
*/
-- Araçlar tablosuna araç modelini ekleyin.
ALTER TABLE araclar
ADD arac_modeli VARCHAR(255);

/*
Veri tabanına örnek veriler ekleyelim.
*/
INSERT INTO sahipler (ad_soyad, telefon, aracsayisi) VALUES
    ('Ahmet Yılmaz', '555-555-5555',1),
    ('Mehmet Öz', '444-444-4444',1),
    ('Emin Kaya', '333-333-3333',1);

INSERT INTO araclar (arac_plaka, sahip_id, arac_modeli) VALUES
    ('34 ABC 23', 1, 'Ford Focus'),
    ('43 DEF 21', 2, 'Renault Clio'),
    ('65 GHI 18', 3, 'Peugeot 208');

INSERT INTO giris_cikislar (arac_id, giris_zamani, cikis_zamani) VALUES
    (1, '2022-12-04 12:00:00', '2022-12-04 16:00:00'),
    (2, '2022-12-04 13:00:00', '2022-12-04 17:00:00'),
    (3, '2022-12-04 14:00:00', '2022-12-04 18:00:00');

go


/* Burada araçlar tablosuna yeni bir araç eklendiğinde ilgili sahibin araç sayısını bir arttıran
trigger oluşturulmuştur.
*/
CREATE TRIGGER tr_araclar_sahip_aracsayisi_update
ON araclar
AFTER INSERT
AS
BEGIN
    UPDATE sahipler
    SET aracsayisi = aracsayisi + 1
    WHERE sahip_id = (SELECT sahip_id FROM inserted);
END;
go

/* Deneme için 1 numaralı araç sahibine yeni bir araç ekleyelim.
*/
INSERT INTO araclar (arac_plaka, sahip_id, arac_modeli) VALUES
    ('22 TU 22', 1, 'Hyundai i30');


----------------------


/* Plakası verilen bir aracın son giriş çıkışını döndüren bir fonksiyon yazalım
*/

go
CREATE FUNCTION dondurGirisCikisID (@aracPlaka VARCHAR(255))
RETURNS INT
AS
BEGIN
    DECLARE @sonGirisCikisID INT;
	DECLARE @arac INT;
    
    -- Burada, aracPlaka ile eşleşen bir arac_id değeri bulunur
    SET @arac=(SELECT arac_id
    FROM araclar
    WHERE arac_plaka = @aracPlaka);
    
 
   SET @sonGirisCikisID = (SELECT TOP(1) giris_cikis_id
    FROM giris_cikislar
    WHERE arac_id = @arac
    ORDER BY giris_cikis_id DESC )
    RETURN @sonGirisCikisID;
END
go


/* Parametre olarak ARAÇ PLAKASINI alan
Sorgunun işletildiği zamanı giriş zamanı giriş çıkışlar tablosuna
ekleyen procedure yazalım.
*/

CREATE PROCEDURE ekleGiris (@aracPlaka VARCHAR(255))
AS
BEGIN
    DECLARE @aracID INT;
    
    -- Burada, aracPlaka ile eşleşen bir arac_id değeri bulunur
    SELECT @aracID = arac_id
    FROM araclar
    WHERE arac_plaka = @aracPlaka;
    
    -- Eşleşen bir arac_id bulunamazsa, işlem sonlandırılır
    IF @aracID IS NULL RETURN;
    
    -- Giriş zamanı olarak sorgu zamanı eklenir
    INSERT INTO giris_cikislar (arac_id, giris_zamani)
    VALUES (@aracID, GETDATE());
END;
go


-- Giriş ekleyelim
EXEC ekleGiris '22 TU 22';
go

/* Önceki fonksiyonu kullanarak plakayı parametre alan ve 
çıkış zamanı ekleyen bir procedure yazalım.
*/
CREATE PROCEDURE ekleCikis (@aracPlaka VARCHAR(255))
AS
BEGIN
    DECLARE @aracID INT;
    DECLARE @sonGirisCikisID INT;
    
    -- Burada, aracPlaka ile eşleşen bir arac_id değeri bulunur
    SELECT @aracID = arac_id
    FROM araclar
    WHERE arac_plaka = @aracPlaka;
    
    -- Eşleşen bir arac_id bulunamazsa, işlem sonlandırılır
    IF @aracID IS NULL RETURN;
    
    -- Önceki fonksiyon kullanarak, arac_id ile ilişkili en son giriş_çıkış_id değeri bulunur
    SELECT @sonGirisCikisID = dbo.dondurGirisCikisID(@aracPlaka);
    
    -- Eşleşen bir giriş_çıkış_id bulunamazsa, işlem sonlandırılır
    IF @sonGirisCikisID IS NULL RETURN;
    
    -- Çıkış zamanı olarak sorgu zamanı eklenir
    UPDATE giris_cikislar
    SET cikis_zamani = GETDATE()
    WHERE giris_cikis_id = @sonGirisCikisID;
END;
go

--- Aynı aracı kullanarak prosedürümüzü deneyelim.
EXEC ekleCikis '22 TU 22';
go

/* Aracın otoparkta kaldığı süreyi dakika cinsinden hesaplayan bir fonksiyon yazalım.
*/
CREATE FUNCTION dakika_hesapla(@giris_cikis_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @giris_zamani DATETIME
    DECLARE @cikis_zamani DATETIME

    SELECT @giris_zamani = giris_zamani, @cikis_zamani = cikis_zamani
    FROM giris_cikislar
    WHERE giris_cikis_id = @giris_cikis_id

    RETURN DATEDIFF(MINUTE, @giris_zamani, @cikis_zamani)
END
go

-- Bu fonksiyonun kullanımı:
-- Kodu alt alta çalıştırdıysanız sıfır dönecektir.
-- ekleGiris ve ekleCikis arasında beklerseniz dakikayı döndürecektir.
SELECT dbo.dakika_hesapla(dbo.dondurGirisCikisID('22 TU 22'))
go

