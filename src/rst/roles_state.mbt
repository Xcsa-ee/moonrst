///|
/// P1-4：自定义角色的渲染规格（标签 + class 列表）。
priv struct RoleDef {
  tag : String
  classes : Array[String]
}

///|
/// 默认解释文本角色：`.. default-role::` 设置，空串表示未设置（走 title-reference）。
/// docutils 的角色表本身就是解析器进程级全局状态，这里沿用同一模型，
/// 在 `parse()` 入口重置，避免多次解析之间互相污染。
let default_role : Ref[String] = { val: "", }

///|
/// `.. role::` 定义的自定义角色表。
let custom_roles : Map[String, RoleDef] = Map([])

///|
fn reset_roles() -> Unit {
  default_role.val = ""
  custom_roles.clear()
}

///|
/// 基角色名 → 渲染标签；None 表示 docutils 里也没有这个基角色。
fn base_tag(base : String) -> String? {
  match base {
    "emphasis" => Some("em")
    "strong" => Some("strong")
    "code" => Some("code")
    "literal" => Some("span")
    "title-reference" | "title" => Some("cite")
    "subscript" | "sub" => Some("sub")
    "superscript" | "sup" => Some("sup")
    _ => None
  }
}

///|
/// 已注册角色名（内置 + 自定义），用于校验 `default-role` 的参数。
fn role_known(name : String) -> Bool {
  if custom_roles.contains(name) {
    return true
  }
  match name {
    "emphasis"
    | "strong"
    | "literal"
    | "code"
    | "math"
    | "subscript"
    | "sub"
    | "superscript"
    | "sup"
    | "title-reference"
    | "title"
    | "abbreviation"
    | "acronym"
    | "raw" => true
    _ => false
  }
}

///|
/// `.. role:: name(base)`：注册自定义角色。
/// 无基角色时是通用角色（`<span class="name">`）；带 `:class:` 时以选项为准，
/// 不再叠加角色名（与 docutils `Role.run` 的 `if 'class' not in options` 一致）。
fn define_role(
  name : String,
  base : String,
  classes : Array[String],
  msgs : Array[String],
) -> Unit {
  let mut tag = "span"
  if !base.is_empty() {
    match base_tag(base) {
      None => {
        msgs.push("Unknown interpreted text role \"" + base + "\".")
        return
      }
      Some(t) => tag = t
    }
  }
  let out = if classes.is_empty() {
    let only : Array[String] = [name]
    only
  } else {
    classes
  }
  if base == "code" || base == "literal" {
    if !out.contains(name) {
      out.push(name)
    }
  }
  if base == "literal" {
    // docutils 的 literal 基角色自带这两个 class
    out.push("docutils")
    out.push("literal")
  }
  custom_roles[name] = { tag, classes: out, }
}
