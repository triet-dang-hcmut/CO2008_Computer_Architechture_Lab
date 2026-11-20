# Lab 3 – Advanced instructions (Lệnh số thực và đọc/ghi file)

- Đề bài: <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/CA_Lab_3.pdf>
- Báo cáo: <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/report/L01_2510249_Lab3.pdf>

## Bài 1 – Giải phương trình bậc hai

Nhập ba số thực a, b, c (lời nhắc `Please insert a: `, `Please insert b: `, `Please insert c: `) và giải phương trình ax² + bx + c = 0. Có 2 nghiệm thì in `There are 2 solutions to x, x1 = ... and x2 = ...`, có 1 nghiệm thì in `There is one solution, x = ...` (nghiệm kép: `There is one solution (double root), x = ...`), vô nghiệm thì in `There is no real solution`. Ví dụ a = 1.2, b = 9.6, c = 1 thì in `x1 = -7.8944 and x2 = -0.1056`; a = 2.4, b = -3.2, c = 3.1 thì in `There is no real solution`.

**Cách làm:**

- **Nhập số thực:** in lời nhắc bằng `syscall 4`, đọc số thực bằng `syscall 6` (kết quả trong `$f0`), chép sang `$f2` (a), `$f4` (b), `$f6` (c) bằng `mov.s`.
- **So sánh số thực:** `c.eq.s`/`c.lt.s` ghi kết quả so sánh vào cờ điều kiện của FPU, `bc1t` nhảy khi cờ đúng, `bc1f` nhảy khi cờ sai. Hằng số 0.0, 2.0, 4.0 khai báo bằng `.float` và nạp bằng `l.s`.
- **a = 0 (`linear`):** phương trình bậc nhất bx + c = 0. b ≠ 0 thì một nghiệm x = −c / b; b = 0, c ≠ 0 thì vô nghiệm; b = c = 0 thì in `There are infinite solutions`.
- **a ≠ 0:** Δ = b² − 4ac (`mul.s`, `sub.s`). Δ < 0 thì vô nghiệm, Δ = 0 thì nghiệm kép x = −b / 2a, Δ > 0 thì tính √Δ bằng `sqrt.s`.
- **Hai nghiệm chính xác hơn:** công thức (−b ± √Δ) / 2a phải trừ hai số gần bằng nhau khi |4ac| ≪ b², số thực 32 bit mất gần hết chữ số có nghĩa (a = 0.0001, b = 100, c = 1 cho x2 = 0 thay vì −0.01). Chương trình dùng công thức tương đương q = −(b + sign(b)·√Δ) / 2, x1 = q / a, x2 = c / q (Vi-ét: x1·x2 = c / a). Sau đó đổi chỗ để luôn in x1 < x2.
- **Thủ tục `print_float`** in `$f12` làm tròn 4 chữ số thập phân rồi bỏ các số 0 ở cuối (−7.8944488 → `-7.8944`, 4.5 → `4.5`, 4.0 → `4.0`), vì `syscall 2` không cho chọn số chữ số thập phân:
  - `$t0` = 1 nếu x < 0, sau đó làm việc với y = |x|. y ≥ 2³¹ thì in bằng `syscall 2`.
  - Phần nguyên: `trunc.w.s` rồi `mfc1` vào `$t1`. Phần thập phân: `cvt.s.w` đổi phần nguyên lại thành số thực, `sub.s` lấy y − phần nguyên, nhân 10000, `round.w.s`, `mfc1` vào `$t2`. Chỉ nhân phần thập phân (< 1) nên không tràn số.
  - Phần thập phân làm tròn thành 10000 thì phần nguyên tăng 1 (0.99996 → `1.0`). Chỉ in `-` khi kết quả khác 0 (−0.00001 → `0.0`).
  - In phần nguyên; phần thập phân bằng 0 thì in `.0`. Ngược lại bỏ các số 0 ở cuối (`delete_zeros_back`), in `.`, thêm các số 0 ở đầu (`add_zeros_front`, ví dụ 634 → `0634`) rồi in phần thập phân.

| | a = 1.2, b = 9.6, c = 1 | a = 2.4, b = −3.2, c = 3.1 |
|---|---|---|
| Δ = b² − 4ac | 92.16 − 4.8 = 87.36 > 0 | 10.24 − 29.76 = −19.52 < 0 |
| √Δ | 9.346657 | – |
| q = −(b + √Δ) / 2 | −9.473329 | – |
| x1 = q / a | −7.894441 → `-7.8944` | – |
| x2 = c / q | −0.105560 → `-0.1056` | – |
| Kết quả | hai nghiệm | `There is no real solution` |

File code (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/file_asm/ex1_lab3.asm>\
Video demo (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/video/video_ex1_lab3.mp4>\
Video demo (Google Drive): <https://drive.google.com/file/d/1QrT5ZUVZSHj0lcH-pL5QNppNpKZqZAUN/view?usp=sharing>

## Bài 2 – Tính tích phân

Nhập các số thực u, v, a, b, c, d, e (lời nhắc `Please insert u: `, `Please insert v: `, …) và tính tích phân từ v đến u của (ax⁶ + bx⁵ + cx) / (d⁴ + e³) dx. Ví dụ u = 1, v = 2, a = 3, b = 4, c = 5, d = 6, e = 7 thì in `-0.0634`.

**Lời giải:** mẫu số không phụ thuộc x nên đưa ra ngoài tích phân. Nguyên hàm của tử số là F(x) = (a/7)x⁷ + (b/6)x⁶ + (c/2)x², theo Newton – Leibniz:

f = (F(u) − F(v)) / (d⁴ + e³),  với d⁴ + e³ ≠ 0.

Kiểm tra với ví dụ: F(1) = 3/7 + 4/6 + 5/2 ≈ 3.595238; F(2) = 384/7 + 256/6 + 10 ≈ 107.523810; d⁴ + e³ = 1296 + 343 = 1639; f = (3.595238 − 107.523810) / 1639 ≈ −0.063410. **Đáp số:** f ≈ −0.0634.

**Cách làm:**

- **Nhập 7 số thực:** mỗi biến một khối riêng: in lời nhắc (`syscall 4`), đọc số thực (`syscall 6`, kết quả trong `$f0`) rồi chép bằng `mov.s`. u, v, a, b, c, d, e nằm trong `$f18`, `$f20`, `$f22`, `$f24`, `$f26`, `$f28`, `$f30` và không bị ghi đè; các phép tính phụ dùng thanh ghi từ `$f0` trở lên.
- **Mẫu số** `$f14` = d⁴ + e³ (d⁴ = (d²)², e³ = e²·e, tạm trong `$f0`, `$f2`). Bằng 0 thì in `Can not calculate: d^4 + e^3 = 0!`.
- **Thủ tục lá `F_calculation`:** x trong `$f12`, trả về F(x) trong `$f0`. Tính x² (`$f2`), x⁶ (`$f4`), x⁷ (`$f6`), rồi từng số hạng a·x⁷/7, b·x⁶/6, c·x²/2 (hằng số 7.0, 6.0, 2.0 nạp vào `$f10`) và cộng dồn. Chỉ dùng `$f0`–`$f10`, không đụng tới `$f14`, `$f16` và các biến nhập.
- Gọi với u, lưu F(u) vào `$f16`; gọi với v; `$f12` = (F(u) − F(v)) / `$f14`. In `The result is: ` rồi gọi `print_float` (giống bài 1: làm tròn 4 chữ số thập phân, bỏ số 0 ở cuối).

| u, v, a, b, c, d, e | In ra |
|---|---|
| 1, 2, 3, 4, 5, 6, 7 | `The result is: -0.0634` |
| 2, 1, 3, 4, 5, 6, 7 | `The result is: 0.0634` |
| 1, 0, 1, 1, 1, −1, −1 | `Can not calculate: d^4 + e^3 = 0!` |
| 1.5, −0.5, 2, −1, 3, 1, 1 | `The result is: 2.994` |

File code (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/file_asm/ex2_lab3.asm>\
Video demo (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/video/video_ex2_lab3.mp4>\
Video demo (Google Drive): <https://drive.google.com/file/d/10rXpU9bqH76e_msbVTacAVwITyQya5UN/view?usp=sharing>

## Bài 3 – Đọc/ghi file và cấp phát bộ nhớ động

Tạo file `raw_input.txt` chứa một dòng `<name>,<id>,<address>,<age>,<religion>` (ví dụ `Davy Jones,2251234,168 Ly Thuong Kiet St District 10 Ward 14 HCMC,69,None`), đọc dòng đó vào một chuỗi cấp phát động trên heap, in ra màn hình theo định dạng dưới đây và ghi kết quả vào file `formatted_result.txt`:

```text
-----Student personal information-----
Name: Davy Jones
ID: 2251234
Address: 168 Ly Thuong Kiet St District 10 Ward 14 HCMC
Age: 69
Religion: None
```

**Cách làm:**

- **Lưu ý:** MARS mở file theo đường dẫn tương đối so với **thư mục chạy MARS**, không phải thư mục chứa file `.asm`. Chạy trong thư mục `Lab_3/file_asm`, ví dụ `java -jar ../../Mars4_5.jar nc sm ex3_lab3.asm`.
- **Mở file để đọc:** `syscall 13` với `$a0` = tên file, `$a1 = 0` (đọc). `$v0` trả về file descriptor (số MARS cấp cho file, file đầu tiên là 3), cất vào `$s0`; `$v0 < 0` (`bltz`) thì in `Can not open file raw_input.txt!`.
- **Cấp phát chuỗi trên heap:** `syscall 9` với `$a0 = 1000`, địa chỉ (trong MARS là `0x10040000`) lưu vào `$s1`.
- **Chép dòng vào chuỗi:** `syscall 14` đọc tối đa 999 byte thẳng vào chuỗi trên heap, số byte đọc được trong `$s2`; đóng file bằng `syscall 16`. `$s2 <= 0` (`blez`) thì báo sai định dạng; ngược lại ghi `'\0'` vào `$s1 + $s2` (ngay sau byte cuối) vì `syscall 14` không tự thêm `'\0'`.
- **Tách 5 trường (`split_fields`):** mảng `fields` (5 word) lưu địa chỉ bắt đầu từng trường. Duyệt bằng `lbu`; gặp `,` (ASCII 44) thì ghi `'\0'` đè lên và lưu địa chỉ ký tự kế tiếp. Dừng khi gặp `'\n'`, `'\r'` (ghi `'\0'` vào đó, `end_of_line`) hoặc `'\0'`, để file kết thúc kiểu Linux, Windows hay không xuống dòng đều đúng. Không đúng 5 trường (`check_fields`) thì in thông báo sai định dạng.
- **Tạo chuỗi kết quả:** cấp phát thêm 2000 byte (`$s3` = đầu chuỗi, `$s6` = vị trí ghi tiếp theo); chuỗi dài nhất chỉ cần 39 + 34 + 5 + 995 + 1 = 1074 byte. Thủ tục lá `append_string` chép chuỗi `$a0` vào `$s6` và tăng `$s6`. Ghi tiêu đề, rồi 5 khối "nhãn + trường (`lw` từ `fields` với độ dời 0, 4, …, 16) + `'\n'`". Độ dài `$s4` = `$s6` − `$s3`.
- **In và ghi file:** in bằng `syscall 4`; mở `formatted_result.txt` với `$a1 = 1`, ghi `$s4` byte từ `$s3` bằng `syscall 15`, đóng file. Màn hình và file dùng chung một chuỗi nên luôn giống nhau.

| i | `fields[i]` | Độ dài | Nội dung |
|:---:|:---:|:---:|---|
| 0 | `0x10040000` | 10 | `Davy Jones` |
| 1 | `0x1004000B` | 7 | `2251234` |
| 2 | `0x10040013` | 46 | `168 Ly Thuong Kiet St District 10 Ward 14 HCMC` |
| 3 | `0x10040042` | 2 | `69` |
| 4 | `0x10040045` | 4 | `None` |

File code (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/file_asm/ex3_lab3.asm>\
File `raw_input.txt` (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/file_asm/raw_input.txt>\
Video demo (Github): <https://github.com/triet-dang-hcmut/CO2008_Computer_Architechture_Lab/blob/main/Lab_3/video/video_ex3_lab3.mp4>\
Video demo (Google Drive): <https://drive.google.com/file/d/1NXoDkgwefntxYcg5YyZsgntLwaqBa-WL/view?usp=sharing>
