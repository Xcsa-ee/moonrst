///|
/// F6.4：标题/目标名 → id。规则对齐 docutils nodes.make_id：
/// 小写 → 非 [a-z0-9] 归并为 '-' → 去首部 [-0-9] → 去尾部 '-'。
pub fn make_id(text : String) -> String {
  let lowered = text.to_lower()
  let buf = StringBuilder()
  let mut last_dash = false
  for c in lowered {
    let code = c.to_int()
    let is_lower = code >= 97 && code <= 122
    let is_digit = code >= 48 && code <= 57
    if is_lower || is_digit {
      buf.write_string(c.to_string())
      last_dash = false
    } else if !last_dash {
      buf.write_string("-")
      last_dash = true
    }
  }
  let mut id = buf.to_string()
  // 去尾部 '-'
  while id.has_suffix("-") {
    id = sub(id, 0, id.length() - 1)
  }
  // 去首部数字与 '-'
  let mut start = 0
  while start < id.length() {
    let code = id.at(start).to_int()
    if (code >= 48 && code <= 57) || code == 45 {
      start = start + 1
    } else {
      break
    }
  }
  sub_from(id, start)
}

///|
/// 生成文档内唯一 id：冲突时追加 -1、-2……（对齐 docutils set_id 行为）。
pub fn unique_id(text : String, used : Array[String]) -> String {
  let base = make_id(text)
  let seed = if base.is_empty() { "id" } else { base }
  if !contains_str(used, seed) {
    used.push(seed)
    return seed
  }
  let mut k = 1
  while contains_str(used, seed + "-" + k.to_string()) {
    k = k + 1
  }
  let id = seed + "-" + k.to_string()
  used.push(id)
  id
}

///|
pub fn contains_str(items : Array[String], target : String) -> Bool {
  let mut found = false
  for it in items {
    if it == target {
      found = true
    }
  }
  found
}
