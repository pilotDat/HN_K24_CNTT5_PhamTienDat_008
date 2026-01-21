drop database if exists baiThiCuoiMon;
create database baiThiCuoiMon;
use baiThiCuoiMon;


-- BẢNG READERS

create table readers (
    reader_id int auto_increment primary key,
    full_name varchar(50) not null,
    email varchar(50) not null unique,
    phone varchar(20),
    created_at date
);


-- BẢNG MEMBERSHIP_DETAILS

create table membership_details (
    card_id int auto_increment primary key,
    reader_id int not null unique,
    membership_type varchar(20) not null,
    expiry_date date not null,
    cccd varchar(20) not null unique,
    foreign key (reader_id) references readers(reader_id),
    check (membership_type in ('standard','vip'))
);


-- BẢNG CATEGORIES

create table categories (
    category_id int auto_increment primary key,
    category_name varchar(100) not null,
    description text
);


-- BẢNG BOOKS

create table books (
    book_id int auto_increment primary key,
    title varchar(200) not null,
    author varchar(100) not null,
    category_id int not null,
    price decimal(10,2) not null,
    stock int not null,
    foreign key (category_id) references categories(category_id),
    check (price > 0),
    check (stock >= 0)
);


-- BẢNG LOAN_RECORDS

create table loan_records (
    loan_id int auto_increment primary key,
    reader_id int not null,
    book_id int not null,
    borrow_date date not null,
    due_date date not null,
    return_date date,
    foreign key (reader_id) references readers(reader_id),
    foreign key (book_id) references books(book_id),
    check (due_date > borrow_date)
);


-- CHÈN DỮ LIỆU

insert into readers (full_name, email, phone, created_at) values 
('Nguyen Van A', 'anv@gmail.com', '901234567', '2022-01-15'),
('Tran Thi B', 'btt@gmail.com','912345678', '2022-05-20'),
('Le Van C','cle@yahoo.com','922334455', '2023-02-10'),
('Pham Minh D','dpham@hotmail.com','933445566', '2023-11-05'),
('Hoang Anh E','ehoang@gmail.com','944556677', '2024-01-12');

insert into membership_details (reader_id, membership_type, expiry_date, cccd) values
(1,'standard','2025-01-15','123456789'),
(2,'vip','2025-05-20','234567890'),
(3,'standard','2024-02-10','345678901'),
(4,'vip','2025-11-05','456789012'),
(5,'standard','2026-01-12','567890123');

insert into categories (category_name, description) values
('IT','Sách về công nghệ thông tin và lập trình'),
('Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
('Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
('Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
('Lich Su','Sách nghiên cứu lịch sử, văn hóa');

insert into books (title, author, category_id, price, stock) values
('Clean Code','Robert C. Martin',1,450000,10),
('Dac Nhan Tam','Dale Carnegie',2,150000,50),
('Harry Potter 1','J.K. Rowling',3,250000,5),
('IELTS Reading','Cambridge',4,180000,0),
('Dai Viet Su Ky','Le Van Huu',5,300000,20);

insert into loan_records (reader_id, book_id, borrow_date, due_date, return_date) values
(1,1,'2023-11-15','2023-11-22','2023-11-20'),
(2,2,'2023-12-01','2023-12-08','2023-12-05'),
(1,3,'2024-01-10','2024-01-17',NULL),
(3,4,'2023-05-20','2023-05-27',NULL),
(4,1,'2024-01-18','2024-01-25',NULL);


-- GIA HẠN 7 NGÀY CHO SÁCH VĂN HỌC CHƯA TRẢ

update loan_records lr
join books b on lr.book_id = b.book_id
join categories c on b.category_id = c.category_id
set lr.due_date = date_add(lr.due_date, interval 7 day)
where c.category_name = 'Van Hoc'
and lr.return_date is null;


-- XÓA HỒ SƠ ĐÃ TRẢ TRƯỚC 10/2023

delete from loan_records
where return_date is not null
and borrow_date < '2023-10-01';


-- PHẦN 2 - TRUY VẤN


-- Câu 1
select b.book_id, b.title, b.price
from books b
join categories c on b.category_id = c.category_id
where c.category_name = 'IT'
and b.price > 200000;

-- Câu 2
select reader_id, full_name, email
from readers
where year(created_at) = 2022
and email like '%@gmail.com';

-- Câu 3
select book_id, title, price
from books
order by price desc
limit 5 offset 2;


--   PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)


-- Câu 1 (6đ):
-- Hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả
-- Chỉ lấy các đơn mượn chưa trả sách

select 
    lr.loan_id as ma_phieu,
    r.full_name as ten_doc_gia,
    b.title as ten_sach,
    lr.borrow_date as ngay_muon,
    lr.return_date as ngay_tra
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null;


-- Câu 2 (7đ):
-- Tính tổng số lượng sách tồn kho của từng danh mục
-- Chỉ hiển thị danh mục có tổng tồn kho > 10

select 
    c.category_name,
    sum(b.stock) as tong_ton_kho
from categories c
join books b on c.category_id = b.category_id
group by c.category_name
having sum(b.stock) > 10;
-- Câu 3 (7đ):
-- Tìm độc giả có hạng thẻ VIP
-- Nhưng CHƯA từng mượn cuốn sách nào có giá > 300.000

select r.full_name
from readers r
join membership_details m on r.reader_id = m.reader_id
where m.membership_type = 'vip'
and r.reader_id not in (
    select distinct lr.reader_id
    from loan_records lr
    join books b on lr.book_id = b.book_id
    where b.price > 300000
);




   -- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
 

-- Câu 1 (5đ):
-- Tạo Composite Index trên bảng loan_records
-- Gồm: borrow_date, return_date

create index idx_loan_dates
on loan_records (borrow_date, return_date);

-- Câu 2 (5đ):
-- Tạo View hiển thị các phiếu mượn quá hạn
-- Điều kiện:
--   + CURDATE() > due_date
--   + return_date IS NULL

create view vw_overdue_loans as
select 
    lr.loan_id as ma_phieu,
    r.full_name as ten_doc_gia,
    b.title as ten_sach,
    lr.borrow_date as ngay_muon,
    lr.due_date as ngay_du_kien_tra
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null
and curdate() > lr.due_date;
