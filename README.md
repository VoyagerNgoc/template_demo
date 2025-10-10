# Cái mình cần ưu tiên là tốc độ code, hiệu năng, hay khả năng maintain lâu dài?





# Template Engine Comparison - ERB vs HAML vs SLIM

So sánh hiệu năng và cú pháp của 3 template engines phổ biến trong Rails.

### Syntax Comparison

**Simple Example:**

```erb
<!-- ERB -->
<div class="product">
  <h3><%= product.name %></h3>
  <% if product.featured %>
    <span class="badge">Featured</span>
  <% end %>
  <p>$<%= product.price %></p>
</div>
```

```haml
-# HAML
.product
  %h3= product.name
  - if product.featured
    %span.badge Featured
  %p= "$#{product.price}"
```

```slim
/ SLIM
.product
  h3 = product.name
  - if product.featured
    span.badge Featured
  p = "$#{product.price}"
```

**Complex Example (Loop):**

```erb
<!-- ERB -->
<% @products.each do |product| %>
  <article class="<%= 'sold-out' unless product.in_stock? %>">
    <h3><%= product.name %></h3>
  </article>
<% end %>
```

```haml
-# HAML
- @products.each do |product|
  %article{class: ("sold-out" unless product.in_stock?)}
    %h3= product.name
```

```slim
/ SLIM
- @products.each do |product|
  article class=("sold-out" unless product.in_stock?)
    h3 = product.name
```


---
# Truy cập
http://localhost:3000/erb   # ERB template
http://localhost:3000/haml  # HAML template  
http://localhost:3000/slim  # SLIM template
```

---

## 📊 So Sánh 3 Templates

### File Structure & Size

**Templates (markup only):**
```
index.html.erb       → 196 lines, 7,156 chars (baseline)
index_haml.html.haml → 144 lines, 5,036 chars (-27% lines, -30% chars)
index_slim.html.slim → 144 lines, 4,958 chars (-27% lines, -31% chars)
```

**Shared CSS:**
```
products.css → 460 lines, 6,522 chars (dùng chung cho cả 3)
```

**Total (template + CSS):**
```
ERB + CSS:  656 lines, 13,678 chars
HAML + CSS: 604 lines, 11,558 chars (-8%)
SLIM + CSS: 604 lines, 11,480 chars (-16%)
```

### Đặc Điểm

| Feature | ERB | HAML | SLIM |
|---------|-----|------|------|
| **Performance** | ⚡⚡⚡ Fastest | ⚡⚡ Slowest | ⚡⚡⚡ Fast |
| **Code Size** | ❌ Longest | ✅ Short | ✅✅ Shortest |
| **Learning Curve** | ✅✅✅ Easy | ✅✅ Medium | ✅✅ Medium |
| **Readability** | ⭐⭐⭐ Good | ⭐⭐⭐⭐ Great | ⭐⭐⭐⭐ Great |
| **Community** | ✅✅✅ Huge | ✅✅ Large | ✅ Medium |
| **Auto-close tags** | ❌ Manual | ✅ Yes | ✅ Yes |


# 🧩 Khi nào nên chọn từng loại Template Engine (ERB, Slim, Haml)

## 🟦 ERB – Khi muốn an toàn, dễ đọc, dễ bảo trì

### ✅ Khi nào chọn
- Dự án **mới, có nhiều người mới, designer/frontend tham gia**.
- Cần **copy HTML từ template/Figma** thường xuyên.
- Team muốn **giảm rủi ro compile, indentation, DSL**.

### 💡 Vì sao
- Cú pháp HTML chuẩn, ai cũng hiểu.
- Tooling mạnh (lint, syntax highlight, diff).
- Tương thích tất cả gem (Rails mặc định).
- Hiệu năng cao, ít GC load.

> **Tóm lại:**  
> Chọn **ERB** nếu muốn *“dễ bảo trì – dễ debug – dễ onboard dev”*.

---

## 🟩 Slim – Khi muốn gọn, hiện đại, hiệu năng tốt

### ✅ Khi nào chọn
- Team Ruby thuần, đã quen cú pháp DSL.
- Dự án lớn, nhiều partial và component (UI modular).
- Muốn code view ngắn, maintain dễ.

### 💡 Vì sao
- Cú pháp cực gọn (`.card` thay vì `<div class="card">`).
- Compile nhanh hơn Haml, gần hiệu năng ERB.
- Giảm 30–50% dòng code view → dễ đọc, dễ scan.
- Tích hợp tốt với `view_component`, `cells`, `trailblazer`.

> **Tóm lại:**  
> Chọn **Slim** nếu team muốn *“view sạch, code nhanh, hiệu năng tốt”*,  
> và chấp nhận cú pháp hơi lạ lúc đầu.

---

## 🟧 Haml – Khi đã có legacy hoặc team thích DSL Ruby

### ✅ Khi nào chọn
- Dự án cũ **đã dùng Haml ổn định**.
- Team **đã quen indentation DSL**, ít copy HTML.
- Không quá quan trọng hiệu năng từng mili-giây.

### 💡 Vì sao
- Cú pháp đẹp, dễ đọc, gần Ruby DSL.
- Nhiều tool cũ (haml-lint, formatter).
- Nhưng render chậm hơn Slim/ERB và nhạy cảm spacing.

> **Tóm lại:**  
> Chỉ chọn **Haml** nếu *project cũ đang dùng*,  
> hoặc team thích cú pháp Ruby DSL truyền thống.


---

## 📈 Đo Performance với Rack Mini Profiler

### 1. Basic Usage (Browser)

Khi truy cập `/erb`, `/haml`, hoặc `/slim`, bạn sẽ thấy badge ở **góc trái màn hình**:

```
┌──────────┐
│ 125ms    │ ← Total time
│ SQL: 15ms│ ← Database time
└──────────┘
```

### 2. Advanced Features

**Memory profiling:**
```
http://localhost:3000/erb?pp=profile-memory
```

**Flamegraph:**
```
http://localhost:3000/erb?pp=flamegraph
```

**Help:**
```
http://localhost:3000/erb?pp=help
```

## 🔬 Benchmark

### Quick Benchmark

```bash
# Chạy tất cả benchmarks
rails benchmark:all

# Hoặc chạy riêng
rails benchmark:templates   # Pure template rendering (accurate nhất)
rails benchmark:memory      # Memory profiling
```
