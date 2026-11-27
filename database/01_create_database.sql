/* Akilli Sehir Afet ve Acil Durum Koordinasyon Sistemi */
/* Calistirma sirasi: 1 */

USE master;
GO

IF DB_ID(N'SmartCityDisasterDB') IS NULL
BEGIN
    CREATE DATABASE SmartCityDisasterDB;
END;
GO

USE SmartCityDisasterDB;
GO

PRINT N'SmartCityDisasterDB kullanima hazir.';
GO
