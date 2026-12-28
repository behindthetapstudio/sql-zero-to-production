# ParcelTrail database

```mermaid
erDiagram
    Depots ||--o{ Parcels : "delivers"
    Parcels ||--o{ Scans : "is scanned"
    Depots ||--o{ Scans : "scans"

    Depots {
        int DepotId PK
        nvarchar City
    }
    Parcels {
        int ParcelId PK
        char TrackingNo UK
        nvarchar Recipient
        int ToDepotId FK
        varchar Status "OnTheWay or Delivered"
        datetime2 CreatedAt
        datetime2 DeliveredAt "added in Episode 20"
    }
    Scans {
        bigint ScanId PK
        int ParcelId FK
        int DepotId FK
        varchar Event
        datetime2 ScannedAt
    }
```

`ScansByMonth` is a copy of `Scans`, cut into one piece for each month. Episode 18 uses it.
