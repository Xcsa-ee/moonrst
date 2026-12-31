///|
/// rst2html 命令行参数的纯逻辑：解析、目录提取与可注入 IO 的执行流程。
/// 抽到独立文件以便 `cli_wbtest.mbt` 直接覆盖（不启动真实进程/不改宿主文件）。
const USAGE : String = "usage: rst2html <in.rst> [-o out.html] [--fragment]"

///|
priv enum CliAction {
  CliRun(String, String, Bool)
  CliReject(Int32, String)
}

///|
priv struct CliIo {
  read_file : (String) -> String?
  write_file : (String, String) -> Bool
  today : String?
}

///|
priv struct CliOutcome {
  code : Int32
  message : String?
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
/// 解析 argv（含 argv[0]）。返回 CliRun(input, output, fragment) 或 CliReject(code, text)。
fn parse_cli(args : Array[String]) -> CliAction {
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
      return CliReject(2, "rst2html: unknown option \"" + a + "\"\n" + USAGE)
    }
    if input == "" {
      input = a
    } else {
      // P0-2：多给的文件名同样是用法错误
      return CliReject(
        2,
        "rst2html: unexpected argument \"" + a + "\"\n" + USAGE,
      )
    }
    i = i + 1
  }
  if input == "" {
    // P0-2：无参数属于用法错误，退出码非 0
    return CliReject(2, USAGE)
  }
  CliRun(input, output, fragment)
}

///|
fn read_optional(path : String) -> String? {
  let text = @fs.read_file_to_string(path) catch { _ => return None }
  Some(text)
}

///|
fn write_checked(path : String, text : String) -> Bool {
  let mut ok = true
  @fs.write_string_to_file(path, text) catch {
    _ => ok = false
  }
  ok
}

///|
fn default_cli_io(today : String?) -> CliIo {
  { read_file: read_optional, write_file: write_checked, today, }
}

///|
/// 在注入的 IO 上执行一次 CLI。成功写文件时 message=None，其余情况 message 为要打印的文本。
fn run_cli(args : Array[String], io : CliIo) -> CliOutcome {
  match parse_cli(args) {
    CliReject(code, text) => { code, message: Some(text), }
    CliRun(input, output, fragment) =>
      match (io.read_file)(input) {
        None =>
          { code: 1, message: Some("rst2html: cannot read \"" + input + "\""), }
        Some(src) => {
          let base_dir = parent_dir(input)
          let clock = match io.today {
            Some(d) =>
              match @rst.parse_iso_date(d) {
                Some(dt) => Some(fn() { dt })
                None => None
              }
            None => None
          }
          let html = @rst.to_html_with(
            src,
            standalone=!fragment,
            base_dir~,
            clock~,
          )
          if output == "" {
            { code: 0, message: Some(html), }
          } else if (io.write_file)(output, html) {
            { code: 0, message: None, }
          } else {
            // P0-2：写失败必须非 0 退出，否则脚本无法察觉
            {
              code: 1,
              message: Some("rst2html: cannot write \"" + output + "\""),
            }
          }
        }
      }
  }
}
