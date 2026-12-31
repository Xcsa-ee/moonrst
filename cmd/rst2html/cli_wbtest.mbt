///|
fn cli_io(
  read_result : String?,
  today : String?,
  write_ok : Bool,
  written : Array[(String, String)],
) -> CliIo {
  {
    read_file: fn(_path) { read_result },
    write_file: fn(path, text) {
      written.push((path, text))
      write_ok
    },
    today,
  }
}

///|
test "CLI parse_cli 基本形态与选项" {
  match parse_cli(["rst2html", "a.rst"]) {
    CliRun(input, output, fragment) => {
      assert_eq(input, "a.rst")
      assert_eq(output, "")
      assert_false(fragment)
    }
    CliReject(_, _) => fail("expected run")
  }
  match parse_cli(["rst2html", "--fragment", "a.rst", "-o", "b.html"]) {
    CliRun(input, output, fragment) => {
      assert_eq(input, "a.rst")
      assert_eq(output, "b.html")
      assert_true(fragment)
    }
    CliReject(_, _) => fail("expected run")
  }
  match parse_cli(["rst2html", "-"]) {
    CliRun(input, output, fragment) => {
      assert_eq(input, "-")
      assert_eq(output, "")
      assert_false(fragment)
    }
    CliReject(_, _) => fail("expected run")
  }
}

///|
test "CLI parse_cli 错误路径" {
  match parse_cli(["rst2html"]) {
    CliReject(code, text) => {
      assert_eq(code, 2)
      assert_true(text.contains("usage:"))
    }
    CliRun(_, _, _) => fail("expected reject")
  }
  match parse_cli(["rst2html", "--bogus", "a.rst"]) {
    CliReject(code, text) => {
      assert_eq(code, 2)
      assert_true(text.contains("unknown option"))
      assert_true(text.contains("usage:"))
    }
    CliRun(_, _, _) => fail("expected reject")
  }
  match parse_cli(["rst2html", "a.rst", "-o"]) {
    CliReject(code, text) => {
      assert_eq(code, 2)
      assert_true(text.contains("unknown option \"-o\""))
    }
    CliRun(_, _, _) => fail("expected reject")
  }
  match parse_cli(["rst2html", "a.rst", "b.rst"]) {
    CliReject(code, text) => {
      assert_eq(code, 2)
      assert_true(text.contains("unexpected argument"))
    }
    CliRun(_, _, _) => fail("expected reject")
  }
}

///|
test "CLI parent_dir 支持 Unix 与 Windows 分隔符" {
  assert_eq(parent_dir("a/b/c.rst"), "a/b")
  assert_eq(parent_dir("a\\b\\c.rst"), "a\\b")
  assert_eq(parent_dir("c.rst"), "")
  assert_eq(parent_dir("/c.rst"), "")
  assert_eq(parent_dir("C:/tmp/c.rst"), "C:/tmp")
}

///|
test "CLI run_cli 输出片段、注入日期并使用输入目录" {
  let written : Array[(String, String)] = []
  let src =
    #|.. |today| date:: %Y-%m-%d
    #|.. include:: 32-include.inc.txt
    #|
    #|Today: |today|.
  let outcome = run_cli(
    ["rst2html", "tests/fixtures/in.rst", "--fragment"],
    cli_io(Some(src), Some("2026-12-19"), true, written),
  )
  assert_eq(outcome.code, 0)
  match outcome.message {
    Some(html) => {
      assert_true(html.contains("Today: 2026-12-19."))
      assert_true(html.contains("Included <em>emphasis</em> text."))
      assert_false(html.contains("<!DOCTYPE html>"))
    }
    None => fail("expected stdout html")
  }
  assert_eq(written.length(), 0)
}

///|
test "CLI run_cli 完整文档、无效日期与空输入" {
  let written : Array[(String, String)] = []
  let outcome = run_cli(
    ["rst2html", "in.rst"],
    cli_io(Some("Title\n=====\n\nBody.\n"), None, true, written),
  )
  assert_eq(outcome.code, 0)
  match outcome.message {
    Some(html) => {
      assert_true(html.contains("<!DOCTYPE html>"))
      assert_true(html.contains("<p>Body.</p>"))
    }
    None => fail("expected doc")
  }
  let bad_date = run_cli(
    ["rst2html", "in.rst", "--fragment"],
    cli_io(
      Some(".. |d| date:: %Y-%m-%d\n\nValue: |d|.\n"),
      Some("not-a-date"),
      true,
      written,
    ),
  )
  assert_eq(bad_date.code, 0)
  match bad_date.message {
    Some(html) => assert_false(html.contains("%Y-%m-%d"))
    None => fail("expected fragment")
  }
  let empty = run_cli(
    ["rst2html", "empty.rst"],
    cli_io(Some(""), None, true, written),
  )
  assert_eq(empty.code, 0)
  match empty.message {
    Some(html) => assert_true(html.contains("<!DOCTYPE html>"))
    None => fail("expected empty document html")
  }
}

///|
test "CLI run_cli -o 写文件成功与失败" {
  let written : Array[(String, String)] = []
  let ok = run_cli(
    ["rst2html", "in.rst", "-o", "out.html"],
    cli_io(Some("Title\n=====\n\nBody.\n"), None, true, written),
  )
  assert_eq(ok.code, 0)
  assert_true(ok.message is None)
  assert_eq(written.length(), 1)
  assert_eq(written[0].0, "out.html")
  assert_true(written[0].1.contains("<p>Body.</p>"))
  let failed = run_cli(
    ["rst2html", "in.rst", "-o", "out.html"],
    cli_io(Some("Body.\n"), None, false, written),
  )
  assert_eq(failed.code, 1)
  match failed.message {
    Some(text) => assert_true(text.contains("cannot write \"out.html\""))
    None => fail("expected write error")
  }
}

///|
test "CLI run_cli 读取失败与参数错误" {
  let written : Array[(String, String)] = []
  let missing = run_cli(
    ["rst2html", "nope.rst"],
    cli_io(None, None, true, written),
  )
  assert_eq(missing.code, 1)
  match missing.message {
    Some(text) => assert_true(text.contains("cannot read \"nope.rst\""))
    None => fail("expected read error")
  }
  let bad_arg = run_cli(
    ["rst2html", "--bogus"],
    cli_io(Some("x"), None, true, written),
  )
  assert_eq(bad_arg.code, 2)
  match bad_arg.message {
    Some(text) => assert_true(text.contains("unknown option"))
    None => fail("expected usage error")
  }
}

///|
test "CLI 默认 IO 包装：读、写、失败与默认入口" {
  match read_optional("examples/samples/hello.rst") {
    Some(text) => assert_true(text.contains("Hello"))
    None => fail("expected sample read")
  }
  assert_true(read_optional("no/such/file.rst") is None)
  let tmp = "_build/cli_wbtest_tmp.txt"
  assert_true(write_checked(tmp, "hello <world>"))
  match read_optional(tmp) {
    Some(text) => assert_eq(text, "hello <world>")
    None => fail("expected temp read")
  }
  @fs.remove_file(tmp) catch {
    _ => ()
  }
  assert_false(write_checked("_build/no-such-dir/x.txt", "x"))
  match default_cli_io(Some("2026-12-19")).today {
    Some(day) => assert_eq(day, "2026-12-19")
    None => fail("expected today")
  }
  let outcome = run_cli(
    ["rst2html", "examples/samples/hello.rst", "--fragment"],
    default_cli_io(None),
  )
  assert_eq(outcome.code, 0)
  match outcome.message {
    Some(html) => assert_true(html.contains("<p>"))
    None => fail("expected fragment output")
  }
}
