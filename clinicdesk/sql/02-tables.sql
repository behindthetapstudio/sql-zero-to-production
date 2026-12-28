USE ClinicDesk;
GO

CREATE TABLE dbo.Patients
(
    PatientId   int IDENTITY(1,1) NOT NULL,
    FullName    nvarchar(100)     NOT NULL,
    Phone       varchar(20)       NOT NULL,
    DateOfBirth date              NULL,
    CONSTRAINT PK_Patients PRIMARY KEY (PatientId)
);

CREATE TABLE dbo.Doctors
(
    DoctorId  int IDENTITY(1,1) NOT NULL,
    FullName  nvarchar(100)     NOT NULL,
    Specialty nvarchar(60)      NOT NULL,
    CONSTRAINT PK_Doctors PRIMARY KEY (DoctorId)
);

CREATE TABLE dbo.Appointments
(
    AppointmentId int IDENTITY(1,1) NOT NULL,
    DoctorId      int               NOT NULL,
    PatientId     int               NOT NULL,
    StartsAt      datetime2(0)      NOT NULL,
    CONSTRAINT PK_Appointments PRIMARY KEY (AppointmentId),
    CONSTRAINT FK_Appointments_Doctors
        FOREIGN KEY (DoctorId)  REFERENCES dbo.Doctors (DoctorId),
    CONSTRAINT FK_Appointments_Patients
        FOREIGN KEY (PatientId) REFERENCES dbo.Patients (PatientId),
    CONSTRAINT UQ_Appointments_DoctorSlot
        UNIQUE (DoctorId, StartsAt)
);
GO
