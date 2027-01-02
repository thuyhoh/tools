# CMake

## I. Giới thiệu chung

* **CMake** là một *build system generator* — công cụ mô tả cách build project (compile, link, include thư viện…), sau đó sinh ra file build cho các công cụ khác như Make, Ninja, hoặc IDE.

### 1. Workflow của CMake

* CMake không trực tiếp compile code mà chỉ đóng vai trò sinh file cấu hình build (ví dụ `Makefile` hoặc `build.ninja`). Sau đó, build tool mới gọi compiler để biên dịch.

![workflow](./imgs/workflow.png)

### 2. Cấu trúc project

```text
my_project/
    ├── CMakeLists.txt      # File CMake chính (root)
    ├── cmake/              # Các module/script CMake phụ trợ (.cmake) & toolchain
    ├── src/                # Source code (.c/.cpp)
    │   ├── main.c
    │   ├── gpio.c
    │   └── ...
    ├── inc/                # Header files (.h)
    │   ├── gpio.h
    │   └── ...
    ├── third_party/        # Thư viện bên thứ ba (optional)
    ├── build/              # Generated build files (không commit git)
    └── docs/               # Tài liệu (optional)
```

---

## II. Thành phần trong `CMakeLists.txt`

### 1. Include & Subdirectory

* Dùng `include()` để nạp thêm code từ một file `.cmake` khác hoặc module có sẵn của CMake (tương tự `#include` trong C):

```cmake
include(cmake/compiler_flags.cmake)
```

* Dùng `add_subdirectory()` để nạp một thư mục chứa `CMakeLists.txt` khác (tạo scope riêng cho biến):

```cmake
add_subdirectory(third_party/my_lib)
```

### 2. Variable

#### `set()`

* Tạo/ghi đè biến thường (chỉ sống trong scope hiện tại và các thư mục con được gọi sau đó). Với danh sách, CMake lưu dưới dạng chuỗi phân tách bởi `;`.

* **Gán giá trị cho biến:**

```cmake
set(VAR_NAME "Hello")
```

* **Truy cập biến:**

```cmake
${VAR_NAME}
```

* **Thêm phần tử cho list:**

```cmake
set(SRC main.cpp foo.cpp bar.cpp)
list(APPEND SRC test.cpp)
# SRC = main.cpp;foo.cpp;bar.cpp;test.cpp
```

* **Lấy phần tử:**

```cmake
list(GET SRC 0 FIRST) # Lấy phần tử ở chỉ mục 0 của SRC
message(STATUS "${FIRST}")
```

* **Xóa biến:**

```cmake
unset(VAR_NAME)
```

* **Biến cache (giữ qua các lần configure):**

```cmake
set(MY_CACHE_VAR "default" CACHE STRING "Mô tả biến")
```

#### `option()`

* Dạng biến cache boolean (`ON`/`OFF`) để người dùng hoặc CI bật/tắt qua dòng lệnh `-DBUILD_TESTS=ON`.

```cmake
option(BUILD_TESTS "Build tests" OFF)
```

### 3. Log

```cmake
message(STATUS "Đang cấu hình dự án...")
```

* Phân biệt các mức log:
  * `STATUS`: Thông tin tiến độ (thường có tiền tố `--`). `message(STATUS "status")`
  * `WARNING` / `AUTHOR_WARNING`: Cảnh báo nhưng vẫn tiếp tục. `message(WARNING "warning")`
  * `SEND_ERROR`: Báo lỗi nhưng vẫn đọc hết file rồi mới dừng generate. `message(SEND_ERROR "error")`
  * `FATAL_ERROR`: Dừng ngay lập tức (dùng khi thiếu compiler, sai MCU, thiếu file bắt buộc). `message(FATAL_ERROR "error")`

### 4. Luồng điều khiển

#### `if / elseif / else / endif`

```cmake
if(BUILD_TESTS)
    message(STATUS "Sẽ build unit tests")
elseif(WIN32)
    message(STATUS "Đang cấu hình trên Windows")
else()
    message(STATUS "Cấu hình mặc định")
endif()
```

#### `foreach / endforeach`

```cmake
set(SRCS main.c gpio.c uart.c)
foreach(FILE ${SRCS})
    message(STATUS "Source file: ${FILE}")
endforeach()
```

### 5. Function và Macro

* **`function()`**: Tạo hàm có *scope riêng* (biến tạo bên trong không làm ảnh hưởng bên ngoài).

```cmake
function(print_info TARGET_NAME)
    message(STATUS "Đang cấu hình target: ${TARGET_NAME}")
endfunction()

print_info(my_app)
```

* **`macro()`**: Tương tự macro trong C, thực thi trực tiếp trong scope hiện tại (không có scope riêng).

---

## III. Cấu trúc một file `CMakeLists.txt` chuẩn

```text
CMakeLists.txt
    └──> Khai báo phiên bản CMake và thông tin project
        └──> Thiết lập chuẩn ngôn ngữ (C/C++, ASM, ...)
            └──> Tạo target chính (executable/library)
                └──> Gắn đường dẫn header, macro và cờ biên dịch theo target
                    └──> Liên kết phụ thuộc
```

### 1. Khai báo phiên bản CMake và thông tin project

#### Minimum version

```cmake
cmake_minimum_required(VERSION 3.22)
```

#### Khai báo project

```cmake
project(MyProject
    VERSION 1.0
    DESCRIPTION "Example"
    LANGUAGES C
)
```

* `MyProject`: Tên dự án.
* `VERSION 1.0`: Phiên bản dự án.
* `DESCRIPTION "Example"`: Mô tả dự án.
* `LANGUAGES C`: Danh sách ngôn ngữ sử dụng (`C`, `CXX`, `ASM`...).

### 2. Thiết lập chuẩn ngôn ngữ

```cmake
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
```

* `CMAKE_<LANGUAGE>_STANDARD`: Đặt chuẩn ngôn ngữ (`C`, `CXX`, `ASM`...).
* `*_STANDARD_REQUIRED ON`: Bắt buộc compiler hỗ trợ chuẩn đã khai báo.
* `*_EXTENSIONS OFF`: Tắt phần mở rộng riêng của compiler (như `-std=gnu11` hay `-std=gnu++17`) để tăng tính khả chuyển.

### 3. Tạo target chính (executable / library)

* **`add_executable()`**: Tạo file thực thi (ví dụ `.exe`, `.elf`).

```cmake
add_executable(my_app src/main.c src/gpio.c)
add_executable(MyProj::App ALIAS my_app) # Tạo bí danh (tên gọi khác)
```

* **`add_library()`**: Tạo thư viện tĩnh (`STATIC`), động (`SHARED`), hoặc chỉ chứa header (`INTERFACE`).

```cmake
add_library(my_driver STATIC src/gpio.c)
add_library(MyProj::Driver ALIAS my_driver)
```

* **`target_sources()`**: Thêm file source vào một target đã tạo sẵn.

```cmake
target_sources(my_app PRIVATE src/uart.c)
```

* **`set_target_properties()` / `get_target_property()`**: Thiết lập hoặc đọc thuộc tính của target (ví dụ: đổi đuôi file xuất ra thành `.elf`).

```cmake
set_target_properties(my_app PROPERTIES SUFFIX ".elf")
```

### 4. Gắn đường dẫn header, macro và cờ biên dịch theo target

Các lệnh `target_*` luôn cần chỉ định phạm vi (**Scope**):

| Scope | Áp dụng cho chính target này? | Truyền sang target khác link tới nó? | Trường hợp sử dụng điển hình |
| :--- | :---: | :---: | :--- |
| **`PRIVATE`** | Có | Không | Thư viện nội bộ, cờ biên dịch riêng của file `.c`/`.cpp`. |
| **`PUBLIC`** | Có | Có | Header `.h` hoặc macro xuất hiện trong API công khai của thư viện. |
| **`INTERFACE`** | Không | Có | Thư viện header-only (chỉ có `.h`, không có `.c`/`.cpp`). |

- **`target_include_directories`**: Thêm đường dẫn chứa file header (.h)
```
target_include_directories(my_app PRIVATE inc/)
```
- **`target_compile_definitions`**: Định nghĩa macro
```
target_compile_definitions(my_app PRIVATE DEBUG_MODE=1 USE_HAL_DRIVER)
```
- **`target_compile_options`** Thêm cờ biên dịch (compiler flags)
```
target_compile_options(my_app PRIVATE -Wall -Wextra -O2)
```

- **`target_compile_features`** Yêu cầu tính năng ngôn ngữ cho riêng target
```
target_compile_features(my_app PRIVATE c_std_11)
```

### 5. Liên kết phụ thuộc


- **`target_link_libraries`** Liên kết thư viện vào target
```
target_link_libraries(my_app PRIVATE my_driver m)
```
- **`target_link_directories`** Thêm đường dẫn tìm thư viện (.a, .lib, .so) nếu không dùng CMake target
```
target_link_directories(my_app PRIVATE third_party/lib)
```
- **`target_link_options`** Thêm cờ cho linker (ví dụ: linker script cho vi điều khiển)
```
target_link_options(my_app PRIVATE -T${CMAKE_SOURCE_DIR}/linker.ld)
```
- **`add_dependencies`** Ép thứ tự build (chỉ dùng khi không liên kết trực tiếp qua target_link_libraries)
```
add_dependencies(my_app generate_version_header)
```
### 6. Quản lý thư viện ngoài & Build Type
#### Tìm thư viện có sẵn (`find_package`)

Dùng khi thư viện đã được cài đặt trên hệ thống (hoặc quản lý qua vcpkg / Conan):

```cmake
find_package(Threads REQUIRED)
target_link_libraries(my_app PRIVATE Threads::Threads)
```

#### Tự động tải thư viện từ Git (`FetchContent`)

Rất tiện lợi để tích hợp các thư viện nhỏ (như Unity, GoogleTest, FreeRTOS) mà không cần copy thủ công vào repo:

```cmake
include(FetchContent)

FetchContent_Declare(
    unity
    GIT_REPOSITORY https://github.com/ThrowTheSwitch/Unity.git
    GIT_TAG        v2.6.0
)
FetchContent_MakeAvailable(unity)

target_link_libraries(my_tests PRIVATE unity)
```

#### Cấu hình động theo Build Type

Dùng cú pháp `$<...>` để áp dụng cờ biên dịch riêng cho `Debug` hoặc `Release` (hỗ trợ cả multi-config generator như Visual Studio/Xcode):

```cmake
target_compile_options(my_app PRIVATE
    $<$<CONFIG:Debug>:-O0 -g3>
    $<$<CONFIG:Release>:-O2 -DNDEBUG>
)
```
---

## IV. Cách chạy lệnh Build thực tế (CLI)

Luôn ưu tiên **out-of-source build** (sinh toàn bộ file build vào thư mục `build/` riêng biệt để giữ sạch source code):

```bash
# 1. Configure & chọn Generator (Ninja hoặc "Unix Makefiles")
cmake -B build -G Ninja

# 2. Configure kèm Build Type (Debug / Release / MinSizeRel) và biến option
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug -DBUILD_TESTS=ON

# 3. Build project
cmake --build build

# 4. Build lại từ đầu (clean trước khi build)
cmake --build build --clean-first

# 5. Xóa sạch thư mục build
rm -rf build
```
