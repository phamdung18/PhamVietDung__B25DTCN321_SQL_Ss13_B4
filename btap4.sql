/*
Phân tích kỹ thuật
1. Số lượng Trigger cần tạo
Cần 2 Trigger:
BEFORE INSERT
-> kiểm tra khi thêm lịch mới
BEFORE UPDATE
-> kiểm tra khi dời lịch cũ
Dùng BEFORE để chặn dữ liệu trước khi ghi xuống database.
2. Logic xử lý
Điều kiện phát hiện trùng lịch
Một lịch bị xem là trùng khi:
Cùng doctor_id
Cùng appointment_date
Và lịch cũ KHÔNG phải Cancelled

không tính các lịch
status = 'Cancelled'

Khi UPDATE chính dòng hiện tại:
appointment_id <> NEW.appointment_id
để tránh tự đụng chính nó.
*/


-- Triển khai mã nguồn
DELIMITER //
CREATE TRIGGER PreventDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_date = NEW.appointment_date
        AND status <> 'Cancelled'
    )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER PreventDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_date = NEW.appointment_date
        AND status <> 'Cancelled'
        AND appointment_id <> NEW.appointment_id
    )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //
DELIMITER ;

-- Kiểm thử nghiệm thu
-- thêm lịch vào khung giờ trống
INSERT INTO Appointments
(
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES
(
    201,
    1,
    2,
    '2026-08-20 09:00:00',
    'Pending'
);

-- thêm lịch trùng giờ với ca pending
INSERT INTO Appointments
(
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES
(
    202,
    3,
    2,
    '2026-08-20 09:00:00',
    'Pending'
);

-- thêm lịch vào khung giờ có ca cancelled
INSERT INTO Appointments
(
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES
(
    203,
    4,
    5,
    '2026-09-01 14:00:00',
    'Pending'
);

-- Update trạng thái Pending -> Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 201;

