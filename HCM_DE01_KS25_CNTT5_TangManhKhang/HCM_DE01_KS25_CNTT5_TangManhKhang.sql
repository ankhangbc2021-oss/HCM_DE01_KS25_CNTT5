CREATE DATABASE ClinicManagement;
USE ClinicManagement;

CREATE TABLE IF NOT EXISTS Medicine (
    id CHAR(5) PRIMARY KEY,
    NameMedicine VARCHAR(255) NOT NULL,
    unit_of_measurement VARCHAR(15) NOT NULL ,
    price DECIMAL(18,2) NOT NULL,
    quantity INT NOT NULL
);

CREATE TABLE IF NOT EXISTS Patient (
    id CHAR(5) PRIMARY KEY,
    NamePatient VARCHAR(255) NOT NULL,
    date_of_birth DATE DEFAULT (CURRENT_DATE) NOT NULL,
    Phone CHAR(15) UNIQUE,
    Address TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS Medical_Record (
    id CHAR(5) PRIMARY KEY,
    examination_date DATE DEFAULT (CURRENT_DATE) NOT NULL,
    diagnosis VARCHAR(100) NOT NULL,
    patientId CHAR(5) NOT NULL,
    FOREIGN KEY (patientId) REFERENCES Patient(id)
);

CREATE TABLE IF NOT EXISTS Prescription_Detail (
    id CHAR(5) PRIMARY KEY,
    patientId CHAR(5) NOT NULL,
    MedicineId CHAR(5) NOT NULL,
    Medical_RecordId CHAR(5) NOT NULL,
    type_of_medicine VARCHAR(150) NOT NULL,
    quantity INT NOT NULL,
    dosage VARCHAR(150) NOT NULL,
    FOREIGN KEY (Medical_RecordId) REFERENCES Medical_Record(id),
    FOREIGN KEY (patientId) REFERENCES Patient(id),
    FOREIGN KEY (MedicineId) REFERENCES Medicine(id)
);

-- Alter: Thêm cột Ma_BHYT (Mã bảo hiểm y tế, kiểu văn bản) vào bảng Patient.
ALTER TABLE Patient ADD COLUMN Id_BHYT VARCHAR(15) NOT NULL;

-- Alter: Đổi tên cột Đơn vị tính thành Don_Vi.
ALTER TABLE Medicine CHANGE unit_of_measurement unit VARCHAR(15) NOT NULL;

-- Drop: Viết câu lệnh xóa bảng Prescription_Detail và bảng Medical_Record.
DROP TABLE IF EXISTS Prescription_Detail;
DROP TABLE IF EXISTS Medical_Record;

-- Insert: Thêm ít nhất 5 bản ghi cho mỗi bảng (Dữ liệu cần có sự liên kết giữa các bảng qua khóa ngoại).
INSERT INTO Medicine (id, NameMedicine, unit_of_measurement, price, quantity) VALUE 
	('M001', 'Paracetamol', 'Viên', 1500, 500),
	('M002', 'Amoxicillin', 'Hộp', 35000, 200),
	('M003', 'Vitamin C', 'Chai', 70000, 100),
	('M004', 'Ibuprofen', 'Hộp', 50000, 150),
	('M005', 'Cefalexin', 'Viên', 2000, 300);

INSERT INTO Patient (id, NamePatient, date_of_birth, Phone, Address) VALUE 
	('P001', 'Nguyễn Văn A', '2000-05-21', '0123456789', 'TP.HCM'),
	('P002', 'Nguyễn Văn B', '2007-07-04', '0298745632', 'Đồng Nai'),
	('P003', 'TRẦN THỊ C', '1999-08-08', NULL, 'Nghệ An'),
	('P004', 'NGỌC TẠ AN', '2001-08-04', '095789641', 'Hà Tĩnh'),
	('P005', 'TRIỆU MINH ĐỨC', '2006-05-08', '0325463789', 'Bình Phước');
    
INSERT INTO Medical_Record (id, examination_date, diagnosis, patientId) VALUE
	('PK001', '2026-05-04','Cảm cúm', 'P001'),
    ('PK002', '2026-03-07','Viêm họng', 'P002'),
    ('PK003', '2026-06-06','Đau đầu', 'P004'),
    ('PK004', '2025-12-29','Sốt nhẹ', 'P005'),
    ('PK005', '2025-10-20','Thiếu vitamin', 'P001');
    
INSERT INTO Prescription_Detail (id, patientId, MedicineId, Medical_RecordId, type_of_medicine, quantity, dosage) VALUES
	('PR001', 'P001', 'M001', 'PK001', 'Giảm đau, hạ sốt', 10, '2 viên/ngày'),
	('PR002', 'P002', 'M002', 'PK002', 'Kháng sinh', 1, '1 hộp/7 ngày'),
	('PR003', 'P004', 'M004', 'PK003', 'Giảm đau', 1, '1 hộp/5 ngày'),
	('PR004', 'P005', 'M003', 'PK004', 'Bổ sung vitamin', 1, '1 chai/ngày'),
	('PR005', 'P001', 'M005', 'PK005', 'Kháng sinh nhẹ', 5, '2 viên/ngày');
    
-- Update: Tăng Đơn giá thêm 5% cho tất cả các loại thuốc có đơn vị tính là 'Hộp'.
UPDATE Medicine 
SET price = price * 1.05 
WHERE unit_of_measurement = 'Hộp';

-- Delete: Xóa thông tin những bệnh nhân chưa cung cấp Số điện thoại (SĐT là NULL).
DELETE FROM Patient 
WHERE Phone IS NULL;

 -- SELECT
--  Tìm tất cả các loại thuốc có đơn giá nằm trong khoảng từ 50,000 VNĐ đến 200,000 VNĐ.
SELECT * FROM Medicine 
WHERE price BETWEEN 50000 AND 200000;

-- Hiển thị Họ tên bệnh nhân và Mã phiếu khám của những người đã đến khám bệnh trong tháng 6 năm 2026.
SELECT Patient.NamePatient, Medical_Record.id AS Medical_Record_id
FROM Patient
JOIN Medical_Record ON Patient.id = Medical_Record.patientid
WHERE month(Medical_Record.examination_date) = 6 AND year(Medical_Record.examination_date) = 2026;

-- Liệt kê danh sách Tên thuốc đã được kê trong phiếu khám có mã là 'PK001'.
SELECT Medicine.NameMedicine
FROM Prescription_Detail
JOIN Medicine ON Prescription_Detail.MedicineId = Medicine.id
WHERE Prescription_Detail.Medical_RecordId = 'PK001';

-- Tìm thông tin những bệnh nhân (Họ tên, SĐT, Địa chỉ) đã từng được kê loại thuốc có tên là 'Amoxicillin'.
SELECT Patient.NamePatient, Patient.Phone, Patient.Address
FROM Patient
JOIN Prescription_Detail ON Patient.id = Prescription_Detail.patientId
JOIN Medicine ON Prescription_Detail.MedicineId = Medicine.id
WHERE Medicine.NameMedicine = 'Amoxicillin';

-- Hiển thị chi tiết (Mã phiếu khám, Tên thuốc, Số lượng cấp, Liều dùng) của các lượt cấp phát thuốc có đơn vị tính là 'Viên'.
SELECT Prescription_Detail.Medical_RecordId, Medicine.NameMedicine, Prescription_Detail.quantity, Prescription_Detail.dosage
FROM Prescription_Detail
JOIN Medicine ON Prescription_Detail.MedicineId = Medicine.id
WHERE Medicine.unit_of_measurement = 'Viên';
