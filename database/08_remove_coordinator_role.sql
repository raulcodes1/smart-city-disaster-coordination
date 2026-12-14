/*
    Coordinator rolunu guvenli kaldirma islemi

    Bu dosya:
    1. Coordinator rolundeki kullanicilari Admin rolune tasir.
    2. Kullanici ID'lerini DEGISTIRMEZ.
    3. Olay, DurumGecmisi, MudahaleAtama ve EkipUyesi kayitlarini SILMEZ
       veya GUNCELLEMEZ.
    4. Coordinator rolu kullanicisiz kaldiktan sonra sadece Rol tablosundaki
       Coordinator satirini siler.

    Calistirmadan once ilk SELECT sonucunu inceleyin.
*/

USE SmartCityDisasterDB;
GO

/* A. On kontrol: Coordinator rolundeki kullanicilar ve bagli kayit sayilari. */
SELECT
    k.KullaniciId,
    k.KullaniciAdi,
    k.Eposta,
    r.RolAdi AS MevcutRol,
    (SELECT COUNT(*) FROM dbo.Olay o WHERE o.OlusturanKullaniciId = k.KullaniciId) AS OlusturduguOlaySayisi,
    (SELECT COUNT(*) FROM dbo.DurumGecmisi dg WHERE dg.DegistirenKullaniciId = k.KullaniciId) AS DurumGecmisiSayisi,
    (SELECT COUNT(*) FROM dbo.MudahaleAtama ma WHERE ma.AtayanKullaniciId = k.KullaniciId) AS AtamaSayisi,
    (SELECT COUNT(*) FROM dbo.EkipUyesi eu WHERE eu.KullaniciId = k.KullaniciId) AS EkipUyelikSayisi
FROM dbo.Kullanici k
INNER JOIN dbo.Rol r ON r.RolId = k.RolId
WHERE r.RolAdi = N'Coordinator'
ORDER BY k.KullaniciId;
GO

/* B. Transaction: sadece kullanici rolunu tasir, sonra bos rol satirini siler. */
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @CoordinatorRoleId INT = (SELECT RolId FROM dbo.Rol WHERE RolAdi = N'Coordinator');
    DECLARE @AdminRoleId INT = (SELECT RolId FROM dbo.Rol WHERE RolAdi = N'Admin');

    IF @CoordinatorRoleId IS NULL
    BEGIN
        PRINT N'Coordinator rolu bulunamadi; islem yapilmadi.';
        COMMIT TRANSACTION;
        RETURN;
    END;

    IF @AdminRoleId IS NULL
        THROW 52001, N'Admin rolu bulunamadi. Islem guvenlik nedeniyle iptal edildi.', 1;

    /* Kullanici kayitlari korunur; yalnizca RolId Admin olarak guncellenir. */
    UPDATE dbo.Kullanici
    SET RolId = @AdminRoleId
    WHERE RolId = @CoordinatorRoleId;

    /* Bu kontrolde sonuc sifir degilse rol silinmez ve tum transaction geri alinir. */
    IF EXISTS (SELECT 1 FROM dbo.Kullanici WHERE RolId = @CoordinatorRoleId)
        THROW 52002, N'Coordinator rolune bagli kullanici kaldi. Islem geri alindi.', 1;

    DELETE FROM dbo.Rol
    WHERE RolId = @CoordinatorRoleId;

    COMMIT TRANSACTION;
    PRINT N'Coordinator kullanicilari Admin rolune tasindi; Coordinator rol kaydi silindi.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* C. Son kontrol: sistemde yalnizca Citizen ve Admin rollerinin kaldigini dogrular. */
SELECT r.RolId, r.RolAdi, COUNT(k.KullaniciId) AS KullaniciSayisi
FROM dbo.Rol r
LEFT JOIN dbo.Kullanici k ON k.RolId = r.RolId
GROUP BY r.RolId, r.RolAdi
ORDER BY r.RolId;
GO

SELECT
    N'Olay' AS Tablo,
    COUNT(*) AS KayitSayisi
FROM dbo.Olay
UNION ALL SELECT N'DurumGecmisi', COUNT(*) FROM dbo.DurumGecmisi
UNION ALL SELECT N'MudahaleAtama', COUNT(*) FROM dbo.MudahaleAtama
UNION ALL SELECT N'EkipUyesi', COUNT(*) FROM dbo.EkipUyesi;
GO
