# RAVENO Backend

Backend cho app Flutter **RAVENO**, làm đúng theo hợp đồng API có sẵn trong repo
frontend (`docs/openapi.yaml` 0.1.0-draft và `docs/API_CONTRACT.md`).

| | |
|---|---|
| Ngôn ngữ | Node.js 20+ (JavaScript) |
| Framework | Express 5 |
| Database | **PostgreSQL** (khuyên dùng bản 18, chạy được từ bản 14) |
| Đăng nhập | JWT access token + refresh token, mật khẩu băm bằng bcrypt |

Backend nằm trong thư mục `backend/`, **không sửa dòng nào** của app Flutter.
Ảnh xe, ảnh cửa phòng và logo được phục vụ thẳng từ `assets/collections/` và
`assets/logos/` của app (không chép thêm bản thứ hai). Dữ liệu seed sinh tự động
từ `lib/data/exhibition.dart`.

---

## 1. Cài đặt trên MacBook

### Bước 1 — Cài Homebrew (bỏ qua nếu đã có)

Mở **Terminal**, kiểm tra bằng `brew -v`. Nếu chưa có, cài theo hướng dẫn ở
https://brew.sh rồi làm theo dòng chữ nó in ra cuối cùng để thêm `brew` vào PATH.

### Bước 2 — Cài Node.js

```bash
brew install node
node -v        # cần v20 trở lên
```

### Bước 3 — Cài PostgreSQL

**Cách A — Homebrew (khuyên dùng):**

```bash
brew install postgresql@18
brew services start postgresql@18     # chạy nền, tự bật lại khi mở máy
echo 'export PATH="$(brew --prefix postgresql@18)/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
psql --version                         # kiểm tra
```

Homebrew tạo sẵn user Postgres **trùng tên user macOS của bạn**, không cần mật khẩu.

**Cách B — Postgres.app (có giao diện, dễ cho người mới):**
tải ở https://postgresapp.com, kéo vào Applications, mở app và bấm **Initialize**.
Sau đó làm theo mục "Configure your $PATH" trên trang đó để dùng được lệnh `psql`.

> Chỉ cài **một** trong hai cách. Cài cả hai sẽ tranh nhau cổng 5432.

Muốn xem dữ liệu bằng giao diện: cài **TablePlus**, **DBeaver** hoặc **pgAdmin**,
kết nối `localhost`, cổng `5432`, database `raveno`.

### Bước 4 — Tạo database

```bash
createdb raveno
```

### Bước 5 — Cấu hình và nạp dữ liệu

```bash
cd backend
npm install
cp .env.example .env
```

Mở file `.env`, sửa dòng `DATABASE_URL` cho đúng tên user macOS của bạn
(xem bằng lệnh `whoami`):

```
DATABASE_URL=postgres://ten_user_mac@localhost:5432/raveno
```

Đổi `JWT_SECRET` thành chuỗi ngẫu nhiên (tạo bằng `openssl rand -hex 32`).

Tạo bảng và dữ liệu mẫu:

```bash
npm run db:setup
```

Kết quả: 17 phòng hãng xe, 39 tác phẩm, 2 tài khoản demo.

> `db:setup` **xoá và tạo lại** toàn bộ bảng. Chỉ chạy khi muốn làm mới dữ liệu.

### Bước 6 — Chạy server

```bash
npm run dev      # tự khởi động lại khi sửa code
# hoặc
npm start
```

Thử: mở http://localhost:3000/v1/health → phải thấy `{"status":"ok"}`.

### Bước 7 — Chạy test tự động

```bash
npm test         # 29 test, gọi thật vào database
```

---

## 2. Tài khoản demo

App chưa có màn đăng ký, nên tài khoản được tạo sẵn:

| Email | Mật khẩu | Ghi chú |
|---|---|---|
| `alex@example.com` | `raveno2026` | Collector thường |
| `vip@example.com` | `raveno2026` | Được vào 6 phòng **Private (Boutique)** |

Tạo thêm tài khoản:

```bash
npm run create-user -- ban@vidu.com "Tên Của Bạn" matkhau123
npm run create-user -- vip2@vidu.com "Khách Mời" matkhau123 --boutique
```

---

## 3. Điện thoại / máy ảo kết nối thế nào

Biến `PUBLIC_BASE_URL` trong `.env` quyết định địa chỉ ảnh mà app nhận được.
Địa chỉ API app cần gọi là `<PUBLIC_BASE_URL>/v1`.

| App chạy trên | `PUBLIC_BASE_URL` |
|---|---|
| iOS Simulator (cùng Mac) | `http://localhost:3000` |
| Android Emulator | `http://10.0.2.2:3000` |
| Điện thoại thật cùng Wi-Fi | `http://<IP của Mac>:3000` (xem IP: `ipconfig getifaddr en0`) |
| Chrome (`flutter run -d chrome`) | `http://localhost:3000` (đã bật CORS) |

Contract yêu cầu app đọc địa chỉ này qua
`--dart-define=API_BASE_URL=http://localhost:3000/v1`.

---

## 4. API — khớp với màn hình nào

Mọi endpoint (trừ `/health` và đăng nhập) cần header
`Authorization: Bearer <accessToken>`.

| Method | Đường dẫn | Màn hình | Ghi chú |
|---|---|---|---|
| GET | `/v1/health` | — | Kiểm tra server sống |
| POST | `/v1/auth/session` | Login | `{email, password}` → Session |
| DELETE | `/v1/auth/session` | Sign out (Profile) | Thu hồi token ngay |
| POST | `/v1/auth/refresh` | — | Đổi refresh token lấy phiên mới khi gặp 401 |
| GET | `/v1/collector` | Profile | |
| PATCH | `/v1/collector` | Profile | Đổi `displayName` |
| GET | `/v1/wings` | Collection | Bộ sưu tập mở A–Z (11), rồi Private A–Z (6, chỉ tài khoản được mời) |
| GET | `/v1/wings/{slug}` | Phòng hãng | Boutique: 403 nếu chưa được mời |
| GET | `/v1/wings/{slug}/works` | Phòng hãng | Boutique: 403 nếu chưa được mời |
| GET | `/v1/works?q=&wing=&cursor=&limit=` | Index (tìm kiếm) | Tìm theo tên model hoặc tên hãng |
| GET | `/v1/works/{id}` | Viewing room | |
| GET | `/v1/saved` | Saved | Mới nhất trước |
| PUT | `/v1/saved/{workId}` | Nút lưu | Gọi nhiều lần vẫn an toàn |
| DELETE | `/v1/saved/{workId}` | Bỏ lưu | |
| POST | `/v1/enquiries` | Forms (viewing / enquiry / sourcing) | Hỗ trợ header `Idempotency-Key` |

Lỗi luôn có dạng:

```json
{ "error": { "code": "validation_failed", "message": "Enter a valid email address.", "details": { "field": "email" } } }
```

Ví dụ gọi bằng Terminal:

```bash
TOKEN=$(curl -s -X POST localhost:3000/v1/auth/session \
  -H 'content-type: application/json' \
  -d '{"email":"alex@example.com","password":"raveno2026"}' | python3 -c 'import sys,json;print(json.load(sys.stdin)["accessToken"])')

curl -s localhost:3000/v1/wings -H "authorization: Bearer $TOKEN"
curl -s "localhost:3000/v1/works?q=ferrari" -H "authorization: Bearer $TOKEN"
```

---

## 5. Database

```
collectors ──< sessions
     │
     ├──< saved_works >── works >── wings
     │
     └──< enquiries ──(tuỳ chọn)── works
```

| Bảng | Nội dung |
|---|---|
| `collectors` | Tài khoản, mật khẩu băm, cờ `boutique_access` |
| `sessions` | Mỗi lần đăng nhập; đăng xuất đặt `revoked_at` |
| `wings` | 17 phòng hãng: quốc gia, tier, logo, ảnh cửa, câu giới thiệu, kiểu treo (`grid/wedge/archive/salon/crest`) |
| `works` | 39 xe: mã cố định `wrk_<slug>`, model, năm, ảnh bìa và ảnh thứ hai kèm kích thước thật, câu giới thiệu (`note`), alt, vị trí |
| `saved_works` | Danh sách đã lưu của từng người |
| `enquiries` | Yêu cầu gửi từ form |

Theo đúng nguyên tắc trong `docs/DESIGN.md`: bảng `works` **không có** giá, số km,
màu hay thông số kỹ thuật.

File: `db/schema.sql` (cấu trúc), `db/seed-data.js` (dữ liệu, **tự sinh**).

Khi `lib/data/exhibition.dart` thay đổi, sinh lại seed rồi nạp lại (chạy từ gốc repo):

```bash
pip3 install pillow
python3 backend/scripts/gen_seed.py > backend/db/seed-data.js
cd backend && npm run db:setup
```

---

## 6. Những điểm cần biết

- **Contract 0.2.0** (`docs/openapi.yaml`) là bản backend này làm theo.
- **`POST /auth/refresh`:** gửi `{ "refreshToken": "..." }`, nhận về Session mới;
  refresh token cũ bị huỷ. App gọi một lần khi gặp 401 rồi gửi lại yêu cầu.
- **Boutique / Private:** tài khoản chưa được mời không nhận 6 phòng Boutique
  trong `/wings`, không tìm thấy xe Boutique trong `/works`, và nhận 403 nếu gọi
  thẳng vào phòng. Quyền nằm ở cột `collectors.boutique_access` và được trả về
  cho app qua `collector.privateAccess`.
- **Mã xe cố định:** `id` của xe là `wrk_<slug>`, nên chạy lại `db:setup` không làm
  mất liên kết. App vẫn coi mã là chuỗi mờ, không tự tách ra.
- **Lời nhắn trong form:** chỉ form *Enquire privately* bắt buộc `message`. Form xem
  xe gửi `preferredTiming`, form tìm xe gửi phần "Your preferences" vào `message`
  (có thể rỗng). Form xem xe và form tìm xe bắt buộc `subject` (tên xe).
- **Giới hạn tốc độ:** sai mật khẩu quá 10 lần / 15 phút → 429 kèm `Retry-After`.
  Gửi quá 20 enquiry mới / giờ → 429. Bộ đếm lưu trong RAM, khởi động lại server là xoá.
- **Thời hạn token:** access token 15 phút, refresh token 30 ngày (đổi trong `.env`).

---

## 7. Lỗi thường gặp trên Mac

| Lỗi | Cách sửa |
|---|---|
| `Không kết nối được PostgreSQL ... ECONNREFUSED` | Postgres chưa chạy: `brew services start postgresql@18` |
| `role "postgres" does not exist` | Trong `DATABASE_URL` dùng tên user macOS (`whoami`), không phải `postgres` |
| `database "raveno" does not exist` | Chạy `createdb raveno` |
| `command not found: psql` | Chưa thêm PATH ở Bước 3, mở lại Terminal |
| `EADDRINUSE :3000` | Cổng 3000 đang bận: đổi `PORT` trong `.env` |
| Postgres không bật sau khi tắt máy đột ngột | Xoá file `postmaster.pid` trong `$(brew --prefix)/var/postgresql@18` rồi start lại |
| App Android không thấy ảnh | `PUBLIC_BASE_URL` phải là `http://10.0.2.2:3000` |
| Ảnh trả 404 | Chạy server từ trong repo (thư mục `backend/` cạnh `assets/`), hoặc đặt `ASSETS_DIR` trong `.env` |
