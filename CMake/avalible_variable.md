# Bảng tổng hợp các biến CMake có sẵn thường dùng

## 1. Thông tin Project & Đường dẫn

| Biến | Ý nghĩa | Ghi chú hay dùng |
| :--- | :--- | :--- |
| `PROJECT_NAME` | Tên project gần nhất (từ `project()`) | Tiện đặt tên target/artifact |
| `PROJECT_VERSION` | Phiên bản project (từ `project(... VERSION ...)`) | Có thể tách `PROJECT_VERSION_MAJOR/MINOR/PATCH` |
| `CMAKE_SOURCE_DIR` | Thư mục gốc chứa `CMakeLists.txt` đầu tiên | Ít dùng trong lib vì dễ vỡ khi làm subproject |
| `CMAKE_BINARY_DIR` | Thư mục build gốc (nơi sinh file) | Thường dùng cho output tổng |
| `CMAKE_CURRENT_SOURCE_DIR` | Thư mục chứa `CMakeLists.txt` hiện tại | **Khuyên dùng** nhất khi trỏ `inc/`, `src/`, `.ld` |
| `CMAKE_CURRENT_BINARY_DIR` | Thư mục build tương ứng với thư mục hiện tại | Dùng xuất `.map`, `.hex`, `.bin` theo target |
| `CMAKE_CURRENT_LIST_DIR` | Thư mục chứa file `.cmake` đang được thực thi | Bắt buộc dùng khi file `.cmake` tự tham chiếu file cạnh nó |

## 2. Ngôn ngữ, Chuẩn & Build Type

| Biến | Ý nghĩa | Ghi chú hay dùng |
| :--- | :--- | :--- |
| `CMAKE_BUILD_TYPE` | Kiểu build (`Debug`, `Release`, `RelWithDebInfo`, `MinSizeRel`) | Có ý nghĩa rõ nhất với single-config generator (Make, Ninja) |
| `CMAKE_C_STANDARD` | Chuẩn C (`99`, `11`, `17`, `23`) | Kết hợp `CMAKE_C_STANDARD_REQUIRED ON` |
| `CMAKE_CXX_STANDARD` | Chuẩn C++ (`11`, `14`, `17`, `20`, `23`) | Tương tự `CMAKE_C_STANDARD` |
| `CMAKE_C_EXTENSIONS` | Bật/tắt extension riêng của compiler (`ON`/`OFF`) | Đặt `OFF` để tăng tính chuẩn hóa |
| `BUILD_SHARED_LIBS` | Mặc định cho `add_library()` không ghi `STATIC`/`SHARED` | `ON` → shared, `OFF` → static |
| `CMAKE_EXPORT_COMPILE_COMMANDS` | Xuất `compile_commands.json` (`ON`/`OFF`) | Rất hữu ích cho `clangd` / VS Code IntelliSense |

## 3. Compiler, Cờ & Binutils (đặc biệt hợp cho C/Embedded)

| Biến | Ý nghĩa | Ghi chú hay dùng |
| :--- | :--- | :--- |
| `CMAKE_C_COMPILER` | Đường dẫn/lệnh C compiler | VD: `gcc`, `arm-none-eabi-gcc` |
| `CMAKE_CXX_COMPILER` | Đường dẫn/lệnh C++ compiler | VD: `g++`, `arm-none-eabi-g++` |
| `CMAKE_ASM_COMPILER` | Đường dẫn/lệnh assembler | Thường đặt giống `arm-none-eabi-gcc` |
| `CMAKE_C_FLAGS` / `CMAKE_CXX_FLAGS` | Cờ chung cho mọi target C/C++ | Trong Modern CMake nên ưu tiên `target_compile_options()` |
| `CMAKE_C_FLAGS_INIT` | Giá trị khởi tạo cờ C (dùng trong toolchain) | Tránh ghi đè thẳng `CMAKE_C_FLAGS` |
| `CMAKE_EXE_LINKER_FLAGS` | Cờ link cho executable | Có thể thay bằng `target_link_options()` |
| `CMAKE_OBJCOPY` / `CMAKE_SIZE` | Tool hậu xử lý binary & xem RAM/Flash | Hay dùng ở `POST_BUILD` cho MCU |

## 4. Toolchain & Cross-Compilation

| Biến | Ý nghĩa | Ghi chú hay dùng |
| :--- | :--- | :--- |
| `CMAKE_TOOLCHAIN_FILE` | File cấu hình toolchain | Truyền qua `-D` hoặc `CMakePresets.json` |
| `CMAKE_SYSTEM_NAME` | Hệ điều hành đích | `Generic` (MCU bare-metal), `Linux`, `Windows` |
| `CMAKE_SYSTEM_PROCESSOR` | Kiến trúc CPU đích | `arm`, `aarch64`, `x86_64` |
| `CMAKE_TRY_COMPILE_TARGET_TYPE` | Kiểu target khi CMake kiểm tra compiler | Đặt `STATIC_LIBRARY` cho bare-metal không có `crt0` |
| `CMAKE_FIND_ROOT_PATH*` | Giới hạn nơi CMake tìm header/lib/package | Gồm `*_MODE_PROGRAM`, `*_MODE_LIBRARY`, `*_MODE_INCLUDE`, `*_MODE_PACKAGE` |

## 5. Tìm kiếm Package & Hệ điều hành

| Biến | Ý nghĩa | Ghi chú hay dùng |
| :--- | :--- | :--- |
| `CMAKE_PREFIX_PATH` | Danh sách thư mục ưu tiên khi `find_package()` | Tiện trỏ SDK, thư viện tự cài, `vcpkg` |
| `CMAKE_MODULE_PATH` | Thư mục chứa `Find*.cmake` hoặc module tự viết | Dùng trước `include()` / `find_package()` |
| `UNIX` / `WIN32` / `APPLE` | Cờ boolean nhận diện OS host | Dùng khi cần nhánh xử lý theo nền tảng |