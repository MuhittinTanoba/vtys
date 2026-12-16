use yeniDB

WHILE (SELECT AVG(Maas) FROM Personel) < 5000 
BEGIN 
	UPDATE Personel SET Maas = Maas * 1.1 
	IF (SELECT MAX(Maas) FROM Personel) > 7500  BREAK 
	ELSE CONTINUE 
END
SELECT MAX(Maas) AS "En Yüksek Maaþ" FROM Personel
