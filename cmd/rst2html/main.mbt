///|
/// F6.7 命令行入口：rst2html <in.rst> [-o out.html] [--fragment]
/// 参数解析与执行逻辑在 cli.mbt（有 wbtest 覆盖）；这里只注入进程 IO。
fn main {
  let outcome = run_cli(
    @env.args(),
    default_cli_io(@env.get_env_var("MOONRST_TODAY")),
  )
  match outcome.message {
    Some(text) => println(text)
    None => ()
  }
  if outcome.code != 0 {
    @env.exit(outcome.code)
  }
}
