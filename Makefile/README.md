# Makefile
## I. Giới thiệu về Makefile
Makefile là một tệp tin được sử dụng để tự động hóa quá trình biên dịch (build), chạy và quản lý một dự án phần mềm.

Makefile thường được sử dụng cùng với công cụ Make, đặc biệt trong các dự án viết bằng C/C++, nhưng cũng có thể dùng cho Python, Java và nhiều ngôn ngữ khác.

#### 1. Cú pháp cốt lõi & Quy tắc (Rules)
- Target: Mục tiêu cần tạo hoặc thao tác.
- Prerequisites (Dependencies): Các file phụ thuộc.
- command: Các câu lệnh shell để tạo ra target

```
<targets>: <prerequisite>
	<command>
```
#### 2. Cơ chế hoạt động
``` sh
make app
```
>=> Make sẽ tìm target app trong Makefile, phân tích các dependency của target này, kiểm tra trạng thái các file liên quan và quyết định những command nào cần được thực thi. 
## II. Thành phần của Makefile

### 1. Phony Targets 
- Dùng .PHONY để khai báo những target không đại diện cho file thực tế.
    > => tránh trường hợp trong thư mục có file trùng tên với target/prerequisite, khiến Make hiểu nhầm rằng target đã hoàn thành.

### 2. Biến & phép gán
#### Biến
##### Biến tự động 
- `$@`: Tên của target hiện tại.

- `$<`: Prerequisite đầu tiên.

- `$^`: Toàn bộ prerequisites (không trùng lặp).

#### Pattern Rules
- ký tự đại diện % để định nghĩa cách tạo ra nhiều target có cùng một cấu trúc. (%.c, %.h, ...)
#### Phép gán 
- `=` (Đánh giá đệ quy/lười): Giá trị chỉ được tính khi biến thực sự được dùng.

- `:=` (Đánh giá ngay lập tức): Khuyến nghị dùng để tránh lỗi ngoài ý muốn và tăng tốc độ.

- `?=` (Gán mặc định): Chỉ gán nếu biến đó chưa từng được định nghĩa trước đó.

- `+=` (Nối thêm): Cộng thêm giá trị vào biến cũ.


### 3. Hàm tích hợp (Functions)
- Function Call Syntax
```
$(function arguments)
```

| Hàm | Chức năng | Ví dụ |
|---|---|---|
| `wildcard` | Tìm file theo pattern | `$(wildcard *.c)` |
| `patsubst` | Thay thế theo pattern | `$(patsubst %.c,%.o,$(SRC))` |
| `subst` | Thay thế chuỗi con | `$(subst .c,.o,$(SRC))` |
| `addprefix` | Thêm tiền tố | `$(addprefix obj/,$(FILES))` |
| `addsuffix` | Thêm hậu tố | `$(addsuffix .o,$(FILES))` |
| `dir` | Lấy đường dẫn thư mục | `$(dir $(FILES))` |
| `notdir` | Lấy tên file | `$(notdir $(FILES))` |
| `filter` | Lọc theo pattern | `$(filter %.c,$(FILES))` |
| `filter-out` | Loại bỏ theo pattern | `$(filter-out %.c,$(FILES))` |
| `shell` | Thực thi lệnh shell | `$(shell pwd)` |

> function -> [Chapter 8 – Functions for Transforming Text](./docs/make.pdf)

#### function if
- `if` trả về `then-part` khi condition => true , `else-part` khi condition => failse
```
$(if condition,then-part,else-part)
```
#### Function foreach
- `foreach` cho phép lặp qua từng phần tử trong một danh sách.
```
$(foreach var,list,text)
```
### 4. Tự động quản lý phụ thuộc Header (C/C++)
- Vấn đề cần giải quyết là: Khi một file Header (.h) thay đổi, Make phải tự động phát hiện những file Source (.c, .cpp) nào sử dụng Header đó để biên dịch lại.
#### Cơ chế tự động tạo Dependency bằng GCC
- Sử dụng các flags có sẵn trong hệ thống tạo ra file `.d` rồi nạp qua lệnh `-include $(DEPS)`

| Option | Chức năng |
|---|---|
| `-MMD` | Tạo file dependency, bỏ qua system headers |
| `-MD` | Tạo file dependency, bao gồm cả system headers |
| `-MF` | Chỉ định tên file dependency đầu ra |
| `-MT` | Chỉ định tên target trong dependency file |
| `-MP` | Tạo dummy target cho các Header dependency |
- Example: 
``` shell
CFLAGS := -Wall -O2 -MMD -MP
SRCS := main.c util.c
OBJS := $(SRCS:.c=.o)
DEPS := $(OBJS:.o=.d)

app: $(OBJS)
	$(CC) -o $@ $^

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

# Nạp các file .d (dấu '-' để bỏ qua lỗi nếu file chưa tồn tại ở lần build đầu)
-include $(DEPS)
```

### 5. Flow control
- `ifeq(arg1, arg2)`: kiểm tra hai giá trị bằng nhau.
- `ifneq(arg1, arg2)`: kiểm tra hai giá trị khác nhau.
- `ifdef \<DEFINE>`: Kiểm tra một biến đã được định nghĩa hay chưa.
- `ifndef \<DEFINE>`: kiểm tra biến chưa được định nghĩa hoặc có giá trị rỗng.
``` makefile
ifeq (arg1, arg2)
    # Commands or variable definitions
else
    # Other commands or variable definitions
endif
```


### 6. Include: Nạp các Makefile khác.
```
project/
├── Makefile
├── config/
│   └── mcu.mk
├── compiler/
│   └── gcc.mk
└── build/
    └── rules.mk
```
- Nạp các file `.mk` vào file Makefile chính
```
include config/mcu.mk
include compiler/gcc.mk
include build/rules.mk
```
<!-- 4. Error handling: error, warning. -->
