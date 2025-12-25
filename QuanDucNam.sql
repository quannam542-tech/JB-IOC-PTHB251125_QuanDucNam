CREATE SCHEMA Kiemtra;
SET search_path TO KiemTra;

create table Customer(
                         customer_id varchar(5) primary key ,
                         customer_full_name varchar(100) not null,
                         customer_email varchar(100) not null UNIQUE,
                         customer_phone varchar(15) not null,
                         customer_address varchar(255) not null
);

create table Room(
                     room_id    varchar(5) primary key ,
                     room_type varchar(50) not null,
                     room_price DECIMAL(10, 2) not null,
                     room_status VARCHAR(20) not null,
                     room_area int not null
);
create table Booking(
                        booking_id serial primary key ,
                        customer_id varchar(5) references Customer(customer_id),
                        room_id varchar(5) references Room(room_id),
                        check_in_date date not null,
                        check_out_date date not null,
                        total_amount DECIMAL(10, 2) not null

);

create table Payment(
                        payment_id serial primary key ,
                        booking_id int references Booking(booking_id),
                        payment_method varchar(50) not null,
                        payment_date date not null,
                        payment_amount DECIMAL(10, 2) not null
);
insert into Customer
values ('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
       ('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
       ('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
       ('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
       ('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');

insert into Room
values ('R001','Single',100.0,'Available',25),
       ('R002','Double',150.0,'Booked',40),
       ('R003','Suite',250.0,'Available',60),
       ('R004','Single',120.0,'Booked',30),
       ('R005','Double',160.0,'Available',35);

insert into Booking (customer_id, room_id, check_in_date, check_out_date, total_amount)
VALUES ('C001','R001','2025-03-01','2025-03-05',400.0),
       ('C002','R002','2025-03-02','2025-03-06',600.0),
       ('C003','R003','2025-03-03','2025-03-07',1000.0),
       ('C004','R004','2025-03-04','2025-03-08',480.0),
       ('C005','R005','2025-03-05','2025-03-09',800.0);

insert into Payment(booking_id, payment_method, payment_date, payment_amount)
VALUES (1,'Cash','2025-03-05',400.0),
       (2,'Credit Card','2025-03-06',600.0),
       (3,'Bank Transfer','2025-03-07',1000.0),
       (4,'Cash','2025-03-08',480.0),
       (5,'Credit Card','2025-03-09',800.0);
--
-- 3. Cập nhật dữ liệu (6 điểm) Viết câu lệnh UPDATE để cập nhật lại total_amount trong bảng Booking
-- theo công thức: total_amount = total_amount * 0.9 cho những bản ghi có ngày check_in trước ngày 3/3/2025.
    UPDATE Booking SET total_amount=total_amount*0.9
    where check_in_date <'2025-3-3';
--  4. Xóa dữ liệu (6 điểm) Viết câu lệnh DELETE để xóa các thanh toán trong bảng Payment nếu:
-- - Phương thức thanh toán (payment_method) là "Cash".
-- - Và tổng tiền thanh toán (payment_amount) nhỏ hơn 500.
    delete FROM Payment
    WHERE payment_method = 'Cash'and payment_amount<500;
--
-- PHẦN 2: Truy vấn dữ liệu
-- 5. (3 điểm) Lấy thông tin khách hàng gồm: mã khách hàng, họ tên, email, số điện thoại
-- được sắp xếp theo họ tên khách hàng giảm dần.
    select c.customer_id,c.customer_full_name,c.customer_email,c.customer_phone from Customer c
    order by c.customer_full_name desc;
--6. (3 điểm) Lấy thông tin các phòng khách sạn gồm: mã phòng, loại phòng, giá phòng và diện tích phòng,
-- sắp xếp theo diện tích phòng tăng dần.
    select r.room_id,r.room_type,r.room_price,r.room_area from Room r
    order by r.room_area asc ;
--  7. (3 điểm) Lấy thông tin khách hàng và phòng khách sạn đã đặt gồm:
--  họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
    select c.customer_full_name,b.room_id,b.check_in_date,b.check_out_date
    from Customer c join Booking B on c.customer_id = B.customer_id;

--   8. (3 điểm) Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng,
--   gồm mã khách hàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán,
--   sắp xếp theo số tiền thanh toán tăng dần.

    select c.customer_id,c.customer_full_name,p.payment_method,p.payment_amount from Customer c join Booking B on c.customer_id = B.customer_id
    join Payment P on B.booking_id = P.booking_id
    order by p.payment_amount asc;
--  9. (3 điểm) Lấy tất cả thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer
--  được sắp xếp theo tên khách hàng (Z-A).
    select *  from Customer order by customer_full_name desc limit 3 offset 1;
-- 10. (5 điểm) Lấy danh sách khách hàng đã đặt ít nhất 2 phòng gồm :
-- mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.

    select c.customer_id,c.customer_full_name,count(b.booking_id) from Customer c join Booking B on c.customer_id = B.customer_id
    group by c.customer_id,c.customer_full_name
    having count(b.booking_id) >1;
-- 11. (5 điểm) Lấy danh sách các phòng từng có ít nhất 3 khách hàng đặt,
-- gồm mã phòng, loại phòng, giá phòng và số lần đã đặt.
    select  r.room_id,r.room_type,r.room_price,count(b.booking_id) from Booking b join Customer C on b.customer_id = C.customer_id
            join room r on b.room_id = r.room_id
    group by r.room_id,r.room_type,r.room_price
    having count(c.customer_id) >2;

--   12. (5 điểm) Lấy danh sách các khách hàng có tổng số tiền đã thanh toán lớn hơn 1000,
--   gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền đã thanh toán.
    select c.customer_id,c.customer_full_name,b.room_id,b.total_amount
    from Customer c join Booking B on c.customer_id = B.customer_id
    where B.total_amount>1000;

-- 13. (6 điểm) Lấy danh sách các khách hàng gồm : mã KH, Họ tên, email, sđt có
-- họ tên chứa chữ "Minh" hoặc địa chỉ ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.
    select c.customer_id,c.customer_full_name,c.customer_email,c.customer_phone from Customer c
    where c.customer_full_name like '%Minh%' or c.customer_address ilike '%Hanoi%'
    order by c.customer_full_name asc;

--  14. (4 điểm)  Lấy danh sách thông tin các phòng gồm : mã phòng, loại phòng, giá , sắp xếp
--  theo giá phòng giảm dần.Chỉ lấy 5 phòng và bỏ qua 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2,
--  biết mỗi trang có 5 phòng).

    select r.room_id,r.room_type,r.room_type  from Room r
    order by r.room_price desc limit 5 offset 5;
-- ---
--  PHẦN 3: Tạo View
-- 15. (5 điểm) Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt,
-- với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-04. Cần hiển thị các thông tin sau:
-- Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng

    create view thongtin_phong_kh as
        select r.room_id,r.room_type,c.customer_id,c.customer_full_name
        from Customer c join Booking B on c.customer_id = B.customer_id
    join kiemtra.room r on B.room_id = r.room_id
    where b.check_in_date <'2025-03-04';

--   16. (5 điểm) Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt,
--   với điều kiện diện tích phòng lớn hơn 30 m². Cần hiển thị các thông tin sau:
--   Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng, Ngày nhận phòng
    create view  thongtin_kh_phong as
select c.customer_id,c.customer_full_name,b.room_id,r.room_area,b.check_in_date
from Customer c join Booking B on c.customer_id = B.customer_id
                join Room R on B.room_id = R.room_id
where R.room_area >30;


--
-- ---
--  PHẦN 4: Tạo Trigger
--  17. (5 điểm) Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking.
--  Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với nội dung
--  “Ngày đặt phòng không thể sau ngày trả phòng được !” và hủy thao tác chèn dữ liệu vào bảng.

    create or REPLACE FUNCTION nam()
    returns trigger
    language  plpgsql
    AS  $$
        begin
            if new.check_in_date >new.check_out_date then
                raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được !';
            end if;
            return new;
        end;
        $$;
 create or REPLACE TRIGGER check_insert_booking
    BEFORE INSERT ON Booking
    FOR EACH ROW
    EXECUTE FUNCTION nam();

-- 18. (5 điểm) Hãy tạo một trigger có tên là update_room_status_on_booking
-- để tự động cập nhật trạng thái phòng thành "Booked" khi một phòng được đặt
-- (khi có bản ghi được INSERT vào bảng Booking).

    create or REPLACE FUNCTION namm()
    returns trigger

    as $$
        begin
            if TG_OP ='INSERT' then
                update KiemTra.Room SET room_status='Booked'
                where room_id=new.room_id;

            end if;
            return new;
        end;
        $$ LANGUAGE plpgsql;

create or REPLACE TRIGGER update_room_status_on_booking
    AFTER INSERT ON Booking
    FOR EACH ROW
    EXECUTE FUNCTION namm();


--PHẦN 5: Tạo Store Procedure
--   19. (5 điểm) Viết store procedure có tên add_customer để thêm mới một khách hàng
--   với đầy đủ các thông tin cần thiết.

    create or REPLACE PROCEDURE add_customer(      p_customer_id text ,
                                                   P_customer_full_name text,
                                                   p_customer_email text ,
                                                   p_customer_phone text ,
                                                   p_customer_address
                                                       text)
    language plpgsql
    as $$
        begin
            insert into Customer
            VALUES ( p_customer_id ,
                     P_customer_full_name,
                     p_customer_email ,
                     p_customer_phone  ,
                     p_customer_address );

        end;

        $$;
call add_customer('C006','Quan Duc Nam','quanducnam@','097970','hanoi');



--    20. (5 điểm) Hãy tạo một Stored Procedure  có tên là
--    add_payment để thực hiện việc thêm một thanh toán mới cho một lần đặt phòng.
--  Procedure này nhận các tham số đầu vào:
-- - p_booking_id: Mã đặt phòng (booking_id).
--   - p_payment_method: Phương thức thanh toán (payment_method).
--   - p_payment_amount: Số tiền thanh toán (payment_amount).
--   - p_payment_date: Ngày thanh toán (payment_date).
create or REPLACE PROCEDURE add_payment(p_booking_id int ,p_payment_method text,
                                        p_payment_date date, p_payment_amount DECIMAL(10, 2))
LANGUAGE plpgsql
AS  $$
    BEGIN
        INSERT INTO Payment(booking_id, payment_method, payment_date, payment_amount) VALUES
                                (p_booking_id  ,p_payment_method ,
                                 p_payment_date , p_payment_amount);
    end;

    $$;
CALL add_payment(1,'Cash','2025-03-08',4000);

