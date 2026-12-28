# ClinicDesk database

GitHub draws this diagram from the text below. When a table changes, change the text in the same commit.

```mermaid
erDiagram
    Patients ||--o{ Appointments : books
    Doctors ||--o{ Appointments : has
    Doctors ||--o{ DoctorSpecialties : has
    Specialties ||--o{ DoctorSpecialties : describes

    Patients {
        int PatientId PK
        nvarchar FullName
        varchar Phone
        date DateOfBirth "optional"
    }
    Doctors {
        int DoctorId PK
        nvarchar FullName
    }
    Appointments {
        int AppointmentId PK
        int DoctorId FK
        int PatientId FK
        datetime2 StartsAt
        varchar Status
    }
    Specialties {
        int SpecialtyId PK
        nvarchar Name
    }
    DoctorSpecialties {
        int DoctorId PK,FK
        int SpecialtyId PK,FK
    }
```
