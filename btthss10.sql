DROP VIEW IF EXISTS ER_Dashboard_View;
DROP TABLE IF EXISTS Vitals_Logs;
DROP TABLE IF EXISTS Patients;

-- ==========================================
-- THAO TÁC 1: THIẾT KẾ TẦNG DỮ LIỆU
-- ==========================================
CREATE TABLE Patients (
    Patient_ID VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID VARCHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

-- ==========================================
-- THAO TÁC 2: TỐI ƯU HÓA TRUY VẤN
-- ==========================================
CREATE INDEX idx_patient_time ON Vitals_Logs(Patient_ID, Record_Time);

-- Dữ liệu mẫu kiểm thử
INSERT INTO Patients (Patient_ID, Full_Name) VALUES 
('BN001', 'Nguyen Van A'), ('BN002', 'Tran Thi B'), ('BN003', 'Le Van C');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time) VALUES
('BN001', 80, '120/80', '2026-05-05 08:00:00'),
('BN001', 130, '140/90', '2026-05-05 09:00:00'), 
('BN002', 60, '110/70', '2026-05-05 08:30:00');    

-- ==========================================
-- THAO TÁC 3: XÂY DỰNG DASHBOARD HIỂN THỊ
-- ==========================================
CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    IFNULL(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate,
    IFNULL(v.Blood_Pressure, 'Pending') AS Blood_Pressure,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level,
    v.Record_Time AS Last_Update
FROM Patients p
LEFT JOIN Vitals_Logs v 
    ON p.Patient_ID = v.Patient_ID 
    AND v.Record_Time = (
        SELECT MAX(Record_Time) 
        FROM Vitals_Logs v2 
        WHERE v2.Patient_ID = p.Patient_ID
    );

SELECT * FROM ER_Dashboard_View;

-- ==========================================
-- THAO TÁC 4: KIỂM TRA TÍNH BẢO MẬT
-- ==========================================
UPDATE ER_Dashboard_View 
SET Heart_Rate = '90' 
WHERE Patient_ID = 'BN001';