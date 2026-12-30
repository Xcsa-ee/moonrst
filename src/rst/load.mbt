///|
/// 宿主注入的日期时间（B5）：只有宿主提供 clock 时才解析 `date` 替换。
pub struct DateTime {
  year : Int32
  month : Int32
  day : Int32
  hour : Int32
  minute : Int32
  second : Int32
}

///|
pub fn DateTime::new(
  year : Int32,
  month : Int32,
  day : Int32,
  hour~ : Int32 = 0,
  minute~ : Int32 = 0,
  second~ : Int32 = 0,
) -> DateTime {
  { year, month, day, hour, minute, second, }
}

///|
/// B1/B3/B4 的加载上下文：限定根目录、拒绝路径穿越、限制大小与递归深度。
priv struct LoadCtx {
  root_dir : String
  mut current_dir : String
  mut include_depth : Int32
  clock : (() -> DateTime)?
  url_fetcher : ((String) -> String?)?
}

///|
fn LoadCtx::new(
  base_dir : String,
  clock : (() -> DateTime)?,
  url_fetcher : ((String) -> String?)?,
) -> LoadCtx {
  let root = normalize_dir(base_dir)
  { root_dir: root, current_dir: root, include_depth: 0, clock, url_fetcher, }
}

///|
/// 路径统一成 `/` 分隔、无首尾斜杠、无 `.` 的形式（不做 `..` 解析）。
fn normalize_dir(path : String) -> String {
  let p = path.replace_all(old="\\", new="/")
  let absolute = p.has_prefix("/")
  let parts = p.split("/")
  let out : Array[String] = []
  for raw in parts {
    let seg = trim_start(raw.to_owned())
    if seg.is_empty() || seg == "." {
      continue
    }
    out.push(seg)
  }
  let joined = join_slash(out)
  if absolute {
    if joined.is_empty() {
      "/"
    } else {
      "/" + joined
    }
  } else {
    joined
  }
}

///|
fn join_slash(parts : Array[String]) -> String {
  let buf = StringBuilder()
  let mut first = true
  for p in parts {
    if !first {
      buf.write_string("/")
    }
    buf.write_string(p)
    first = false
  }
  buf.to_string()
}

///|
fn has_scheme_or_absolute(path : String) -> Bool {
  if path.is_empty() {
    return true
  }
  let first = path.at(0).to_int()
  if first == 47 || first == 92 {
    return true
  }
  // Windows 盘符或任何 `:` 都拒绝
  for c in path {
    if c == ':' {
      return true
    }
  }
  false
}

///|
/// 相对路径安全解析：拒绝绝对路径、`..` 段和越出根目录的路径。
/// 返回 (resolved, dir_of_file) 或 None 表示被拒绝。
fn resolve_guarded(ctx : LoadCtx, raw_path : String) -> (String, String)? {
  let path_text = trim_start(raw_path)
  if path_text.is_empty() || has_scheme_or_absolute(path_text) {
    return None
  }
  let normalized = path_text.replace_all(old="\\", new="/")
  let segs : Array[String] = []
  for part in normalized.split("/") {
    let seg = part.to_owned()
    if seg.is_empty() || seg == "." {
      continue
    }
    if seg == ".." {
      return None
    }
    segs.push(seg)
  }
  if segs.length() == 0 {
    return None
  }
  let absolute = ctx.current_dir.has_prefix("/")
  let current = if absolute {
    sub_from(ctx.current_dir, 1)
  } else {
    ctx.current_dir
  }
  let base_parts : Array[String] = []
  if !current.is_empty() {
    for part in current.split("/") {
      let seg = part.to_owned()
      if !seg.is_empty() {
        base_parts.push(seg)
      }
    }
  }
  for seg in segs {
    base_parts.push(seg)
  }
  let joined = join_slash(base_parts)
  let resolved = if absolute { "/" + joined } else { joined }
  if !ctx.root_dir.is_empty() && resolved != ctx.root_dir {
    let within = if ctx.root_dir == "/" {
      resolved.has_prefix("/")
    } else {
      resolved.has_prefix(ctx.root_dir + "/")
    }
    if !within {
      return None
    }
  }
  let file_dir = parent_dir(resolved)
  Some((resolved, file_dir))
}

///|
fn parent_dir(path : String) -> String {
  match path.rev_find("/") {
    Some(pos) => sub(path, 0, pos)
    None => ""
  }
}

///|
const MAX_FILE_CHARS : Int32 = 200000

///|
fn read_guarded(ctx : LoadCtx, raw_path : String) -> String? {
  match resolve_guarded(ctx, raw_path) {
    None => None
    Some((resolved, _)) => {
      let text = @fs.read_file_to_string(resolved) catch { _ => return None }
      if text.length() > MAX_FILE_CHARS {
        None
      } else {
        Some(text)
      }
    }
  }
}

///|
/// B4：仅允许 http/https，拒绝无主机或带空白/控制字符的 URL。
fn url_allowed(url : String) -> Bool {
  let u = trim_start(url)
  let rest = if u.has_prefix("http://") {
    sub_from(u, 7)
  } else if u.has_prefix("https://") {
    sub_from(u, 8)
  } else {
    return false
  }
  if rest.is_empty() {
    return false
  }
  for c in rest {
    let code = c.to_int()
    if code <= 32 || code == 127 {
      return false
    }
  }
  true
}

///|
fn fetch_guarded(ctx : LoadCtx, url : String) -> String? {
  if !url_allowed(url) {
    return None
  }
  match ctx.url_fetcher {
    None => None
    Some(fetch) =>
      match fetch(trim_start(url)) {
        None => None
        Some(text) =>
          if text.length() > MAX_FILE_CHARS {
            None
          } else {
            Some(text)
          }
      }
  }
}

///|
fn two_digits(n : Int32) -> String {
  if n < 10 {
    "0" + n.to_string()
  } else {
    n.to_string()
  }
}

///|
fn four_digits(n : Int32) -> String {
  if n >= 1000 {
    n.to_string()
  } else if n >= 100 {
    "0" + n.to_string()
  } else if n >= 10 {
    "00" + n.to_string()
  } else {
    "000" + n.to_string()
  }
}

///|
fn month_name(n : Int32, short~ : Bool = false) -> String {
  let full = [
    "January", "February", "March", "April", "May", "June", "July", "August", "September",
    "October", "November", "December",
  ]
  if n < 1 || n > 12 {
    return ""
  }
  if short {
    full[n - 1][:3].to_owned()
  } else {
    full[n - 1]
  }
}

///|
/// B5：有限的 strftime 子集（足够覆盖 date 指令常用格式）；未知转换原样保留。
fn format_datetime(fmt : String, dt : DateTime) -> String {
  let buf = StringBuilder()
  let mut i = 0
  while i < fmt.length() {
    let c = fmt.at(i).to_int()
    if c == 37 && i + 1 < fmt.length() {
      let spec = fmt.at(i + 1).to_int()
      let out = match spec {
        37 => "%"
        89 => four_digits(dt.year)
        121 => two_digits(dt.year % 100)
        109 => two_digits(dt.month)
        100 => two_digits(dt.day)
        72 => two_digits(dt.hour)
        77 => two_digits(dt.minute)
        83 => two_digits(dt.second)
        66 => month_name(dt.month)
        98 => month_name(dt.month, short=true)
        _ => ""
      }
      if out.is_empty() {
        buf.write_string(sub(fmt, i, i + 2))
      } else {
        buf.write_string(out)
      }
      i = i + 2
    } else {
      let units = if c >= 0xD800 && c <= 0xDBFF { 2 } else { 1 }
      buf.write_string(sub(fmt, i, i + units))
      i = i + units
    }
  }
  buf.to_string()
}

///|
/// 默认 date 格式与 docutils 一致：`%Y-%m-%d`。
fn format_today(dt : DateTime, fmt : String) -> String {
  let pattern = if fmt.is_empty() { "%Y-%m-%d" } else { fmt }
  format_datetime(pattern, dt)
}

///|
/// 供 CLI 从 `MOONRST_TODAY=YYYY-MM-DD` 构造固定时钟（仅测试/可复现运行使用）。
pub fn parse_iso_date(text : String) -> DateTime? {
  let t = trim_start(text)
  if t.length() < 10 {
    return None
  }
  let y = parse_dec(sub(t, 0, 4))
  let m = parse_dec(sub(t, 5, 7))
  let d = parse_dec(sub(t, 8, 10))
  match (y, m, d) {
    (Some(year), Some(month), Some(day)) =>
      Some(DateTime::new(year, month, day))
    _ => None
  }
}
