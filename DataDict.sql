select * from sysusers

select * from sys.databases

select * from sys.tables

select * from sysobjects where name in ('Öðrenciler', 'Notlar', 'Dersler')

select * from sysobjects where name like 'PK%' or name like 'FK%'

select * from syscolumns where id = (select id from sysobjects where name = 'Öðrenciler')
select * from sys.columns where object_id = (select object_id from sys.objects where name = 'Öðrenciler')

----- Stored Procedures ----- (exec veya execute yazýlmasa da olur)
--execute sp_tables
--execute sp_helptrigger Dersler 
--exec sp_spaceused Personel
--sp_help Personel
--sp_help Bolumler
--sp_who