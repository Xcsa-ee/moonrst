///|
/// F6.7 命令行入口：rst2html <in.rst> [-o out.html] [--fragment]
fn usage() -> Unit {
  println("usage: rst2html <in.rst> [-o out.html] [--fragment]")
}

///|
fn parent_dir(path : String) -> String {
  let mut cut = -1
  for i, c in path {
    if c == '/' || c == '\\' {
      cut = i
    }
  }
  if cut < 0 {
    ""
  } else {
    path[:cut].to_owned()
  }
}

///|
fn main {
  let args = @env.args()
  let mut input = ""
  let mut output = ""
  let mut fragment = false
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "-o" && i + 1 < args.length() {
      output = args[i + 1]
      i = i + 2
      continue
    }
    if a == "--fragment" {
      fragment = true
      i = i + 1
      continue
    }
    if a.has_prefix("-") && a != "-" {
      // P0-2：未知选项不能被当成输入文件名
      println("rst2html: unknown option \"" + a + "\"")
      usage()
      @env.exit(2)
      return
    }
    if input == "" {
      input = a
    } else {
      // P0-2：多给的文件名同样是用法错误
      println("rst2html: unexpected argument \"" + a + "\"")
      usage()
      @env.exit(2)
      return
    }
    i = i + 1
  }
  if input == "" {
    usage()
    // P0-2：无参数属于用法错误，退出码非 0
    @env.exit(2)
    return
  }
  let src = @fs.read_file_to_string(input) catch { _ => "" }
  if src == "" && !@fs.path_exists(input) {
    println("rst2html: cannot read \"" + input + "\"")
    @env.exit(1)
    return
  }
  let base_dir = parent_dir(input)
  let clock = match @env.get_env_var("MOONRST_TODAY") {
    Some(d) =>
      match @rst.parse_iso_date(d) {
        Some(dt) => Some(fn() { dt })
        None => None
      }
    None => None
  }
  let html = @rst.to_html_with(src, standalone=!fragment, base_dir~, clock~)
  if output == "" {
    println(html)
  } else {
    let mut write_ok = true
    @fs.write_string_to_file(output, html) catch {
      _ => write_ok = false
    }
    if !write_ok {
      // P0-2：写失败必须非 0 退出，否则脚本无法察觉
      println("rst2html: cannot write \"" + output + "\"")
      @env.exit(1)
    }
  }
}
