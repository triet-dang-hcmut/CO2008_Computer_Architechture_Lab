# Hướng dẫn chạy file MIPS (.asm) bằng VS Code + MARS

Áp dụng cho tất cả các bài trong `Lab_1`, `Lab_2`, `Lab_3`. Repo có sẵn `.vscode/tasks.json` để dịch (assemble), chạy, hoặc mở file `.asm` trong MARS ngay từ VS Code.

## 1. Yêu cầu

- **Java** đã cài và có trong `PATH`. Kiểm tra bằng `java -version` trong terminal.
- **Windows + PowerShell**: các task mở giao diện MARS dùng lệnh `Start-Process` của PowerShell, nên terminal mặc định của VS Code phải là PowerShell (mặc định trên Windows; đổi bằng `Ctrl + Shift + P` → `Terminal: Select Default Profile`).
- Mở **cả thư mục repo** trong VS Code (`File → Open Folder…` → `CO2008_Computer_Architechture_Lab`), không mở lẻ từng file, vì các task tìm `Mars4_5.jar` và `MarsOpen.jar` ở thư mục gốc (`${workspaceFolder}`).
- (Không bắt buộc) Extension tô màu cú pháp MIPS, ví dụ **MIPS Support**.

## 2. Các task có sẵn

Tất cả task chạy trên **file đang mở** trong editor (`${file}`), nên phải bấm vào tab file `.asm` cần chạy trước. **Nhớ `Ctrl + S` lưu file trước khi chạy**, vì MARS đọc file trên ổ đĩa. Task nào không có tổ hợp phím thì chọn bằng `Ctrl + Shift + P` → `Tasks: Run Task`.

| Task | Tổ hợp phím | Việc nó làm | Khi nào dùng |
|---|---|---|---|
| **VS Code: Run** *(build task mặc định)* | `Ctrl + Shift + B` hoặc `F5` | Chạy `java -jar Mars4_5.jar nc sm <file>`: dịch rồi chạy chương trình ngay trong terminal của VS Code. Nhập/xuất (`syscall`) đều qua terminal. | Chạy thử nhanh, nhập dữ liệu và xem kết quả. |
| **VS Code: Assemble** | – | Chạy `java -jar Mars4_5.jar nc a <file>`: chỉ dịch, không chạy. | Kiểm tra lỗi cú pháp. Không in gì nghĩa là dịch thành công. |
| **MARS: Mở file trong MARS + Assemble** | `F3` | Mở giao diện MARS với file hiện tại và assemble sẵn (như đã bấm F3 trong MARS). | Chạy từng lệnh (step), xem thanh ghi, bộ nhớ; quay video demo. |
| **MARS: Mở file trong MARS (không Assemble)** | `Shift + F3` | Mở giao diện MARS với file hiện tại, chưa assemble. | Muốn sửa code trong MARS trước khi chạy. |
| **MARS: Mở giao diện MARS trống (không mở file sẵn)** | – | Mở MARS trống, không kèm file. | Mở MARS bình thường. |

Ý nghĩa các tham số MARS: `nc` không in dòng bản quyền, `sm` bắt đầu chạy từ nhãn `main`, `a` chỉ assemble.

### Gán phím tắt F5, F3, Shift + F3

`Ctrl + Shift + B` có sẵn vì task Run là build task mặc định. Các phím còn lại phải thêm vào `keybindings.json` (`Ctrl + Shift + P` → `Preferences: Open Keyboard Shortcuts (JSON)`):

```json
[
  {
    "key": "f5",
    "command": "workbench.action.tasks.runTask",
    "args": "VS Code: Run (Ctrl + Shift + B | F5)",
    "when": "resourceExtname == .asm && resourcePath =~ /CO2008_Computer_Architechture_Lab/"
  },
  {
    "key": "f3",
    "command": "workbench.action.tasks.runTask",
    "args": "MARS: Mở file trong MARS + Assemble (F3)",
    "when": "resourceExtname == .asm && resourcePath =~ /CO2008_Computer_Architechture_Lab/"
  },
  {
    "key": "shift+f3",
    "command": "workbench.action.tasks.runTask",
    "args": "MARS: Mở file trong MARS (không Assemble) (Shift + F3)",
    "when": "resourceExtname == .asm && resourcePath =~ /CO2008_Computer_Architechture_Lab/"
  }
]
```

- `"args"` phải ghi **đúng y hệt `label`** trong `tasks.json`, kể cả phần trong ngoặc. Đổi tên task thì phải sửa lại ở đây.
- `keybindings.json` áp dụng cho mọi workspace (VS Code không hỗ trợ đặt file này trong `.vscode`). Điều kiện `when` giới hạn phím tắt chỉ có tác dụng với file `.asm` trong repo này; ở chỗ khác, `F5` (Debug), `F3` (Find Next), `Shift + F3` (Find Previous) vẫn như bình thường.

## 3. Phím tắt VS Code hay dùng

| Phím tắt | Chức năng |
|---|---|
| `Ctrl + Shift + B` | Chạy **VS Code: Run** |
| `Ctrl + Shift + P` | Command Palette: `Tasks: Run Task`, `Tasks: Rerun Last Task`, … |
| `Ctrl + P`, gõ `task ` | Chọn nhanh task theo tên |
| `` Ctrl + ` `` | Ẩn/hiện terminal |
| `Ctrl + C` (trong terminal) | Dừng chương trình đang chạy (ví dụ bị kẹt vòng lặp vô hạn) |
| `Ctrl + S` | Lưu file |
| `Ctrl + /` | Comment/bỏ comment dòng (`#`, cần extension MIPS) |
| `Alt + ↑` / `Alt + ↓` | Di chuyển dòng code lên/xuống |
| `Ctrl + D` | Chọn từ tiếp theo giống từ đang chọn (sửa tên nhãn, thanh ghi hàng loạt) |

## 4. Phím tắt trong giao diện MARS

| Phím | Chức năng |
|---|---|
| `F3` | Assemble |
| `F5` | Go: chạy cả chương trình |
| `F7` | Step: chạy từng lệnh |
| `F8` | Backstep: lùi lại một lệnh |
| `F12` | Reset: chạy lại từ đầu |

Khi step, xem cửa sổ **Registers** (thanh ghi nguyên), tab **Coproc 1** (thanh ghi số thực `$f0`–`$f31`) và **Data Segment** (bộ nhớ). Kết quả in ra nằm ở tab **Run I/O** bên dưới, nhập dữ liệu cũng ở đó.

## 5. Lưu ý cho từng lab

### Lab 1 – Arithmetic instructions

- Chạy bằng `VS Code: Run`, nhập dữ liệu trong terminal theo lời nhắc rồi Enter.
- Bài 1 (`ex1_lab1.asm`) đọc chuỗi nên gõ tên rồi Enter. Bài 5 dùng mảng khai báo sẵn, không cần nhập.
- Bài 6, 7 là bài tính toán, không có file `.asm` (lời giải trong `README.md` và báo cáo).

### Lab 2 – Branches and procedures

- Các bài nhập số nguyên trong terminal. Bài 3 nhập 10 phần tử, gõ từng số rồi Enter.
- Bài 4 (giai thừa đệ quy): nên mở bằng `F3` rồi step (`F7`) trong MARS để xem `$sp`, `$ra` thay đổi qua mỗi lần gọi.

### Lab 3 – Advanced instructions

- **Bài 1, 2 (số thực):** nhập số thực trực tiếp trong terminal, ví dụ `1.2`, `-3.2`, `1`. Khi step trong MARS, xem `$f0`–`$f31` ở tab **Coproc 1**.
- **Bài 3 (đọc/ghi file):** MARS mở file theo đường dẫn tương đối so với **thư mục chạy MARS**, không phải thư mục chứa file `.asm`. Các task chạy từ thư mục gốc của repo, nên chương trình sẽ báo `Can not open file raw_input.txt`. Chạy tay trong thư mục bài:

  ```powershell
  cd Lab_3/file_asm
  java -jar ../../Mars4_5.jar nc sm ex3_lab3.asm
  ```

  Kết quả được ghi vào `Lab_3/file_asm/formatted_result.txt`. Hoặc thêm `"options": { "cwd": "${fileDirname}" }` vào task `VS Code: Run` để task luôn chạy trong thư mục của file đang mở.
