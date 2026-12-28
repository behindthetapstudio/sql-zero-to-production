-- Episode 15: depots, parcels, and one row for every time a parcel is scanned
USE ParcelTrail;
GO
CREATE TABLE dbo.Depots
(
    DepotId int NOT NULL CONSTRAINT PK_Depots PRIMARY KEY,
    City    nvarchar(50) NOT NULL
);

CREATE TABLE dbo.Parcels
(
    ParcelId   int IDENTITY  CONSTRAINT PK_Parcels PRIMARY KEY,
    TrackingNo char(12)      NOT NULL,
    Recipient  nvarchar(100) NOT NULL,
    ToDepotId  int           NOT NULL CONSTRAINT FK_Parcels_Depots REFERENCES dbo.Depots (DepotId),
    Status     varchar(12)   NOT NULL CONSTRAINT CK_Parcels_Status CHECK (Status IN ('OnTheWay', 'Delivered')),
    CreatedAt  datetime2(0)  NOT NULL
);

CREATE TABLE dbo.Scans
(
    ScanId    bigint IDENTITY CONSTRAINT PK_Scans PRIMARY KEY,
    ParcelId  int          NOT NULL CONSTRAINT FK_Scans_Parcels REFERENCES dbo.Parcels (ParcelId),
    DepotId   int          NOT NULL CONSTRAINT FK_Scans_Depots  REFERENCES dbo.Depots (DepotId),
    Event     varchar(16)  NOT NULL,
    ScannedAt datetime2(0) NOT NULL
);
GO
