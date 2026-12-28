USE ClinicDesk;
GO

-- Episode 2: one doctor can have many specialties, and one specialty has many doctors.
CREATE TABLE dbo.Specialties
(
    SpecialtyId int IDENTITY(1,1) NOT NULL,
    Name        nvarchar(60)      NOT NULL,
    CONSTRAINT PK_Specialties PRIMARY KEY (SpecialtyId),
    CONSTRAINT UQ_Specialties_Name UNIQUE (Name)
);

CREATE TABLE dbo.DoctorSpecialties
(
    DoctorId    int NOT NULL,
    SpecialtyId int NOT NULL,
    CONSTRAINT PK_DoctorSpecialties PRIMARY KEY (DoctorId, SpecialtyId),
    CONSTRAINT FK_DoctorSpecialties_Doctors
        FOREIGN KEY (DoctorId)    REFERENCES dbo.Doctors (DoctorId),
    CONSTRAINT FK_DoctorSpecialties_Specialties
        FOREIGN KEY (SpecialtyId) REFERENCES dbo.Specialties (SpecialtyId)
);
GO

-- Move the existing values before removing the old column
INSERT INTO dbo.Specialties (Name)
SELECT DISTINCT Specialty FROM dbo.Doctors;

INSERT INTO dbo.DoctorSpecialties (DoctorId, SpecialtyId)
SELECT d.DoctorId, s.SpecialtyId
FROM dbo.Doctors AS d
JOIN dbo.Specialties AS s ON s.Name = d.Specialty;
GO

ALTER TABLE dbo.Doctors DROP COLUMN Specialty;
GO

-- Now Dr. Nair can have a second one
INSERT INTO dbo.Specialties (Name) VALUES (N'Diabetes care');

INSERT INTO dbo.DoctorSpecialties (DoctorId, SpecialtyId)
SELECT 1, SpecialtyId FROM dbo.Specialties WHERE Name = N'Diabetes care';

SELECT d.FullName, s.Name AS Specialty
FROM dbo.Doctors AS d
JOIN dbo.DoctorSpecialties AS ds ON ds.DoctorId = d.DoctorId
JOIN dbo.Specialties AS s ON s.SpecialtyId = ds.SpecialtyId
ORDER BY s.Name;
GO
