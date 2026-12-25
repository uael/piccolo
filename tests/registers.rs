use piccolo::{Closure, Executor, Lua};

/// Runs a source, and gives `None` where it needs more registers or levels than there are.
fn run(source: &str) -> Option<i64> {
    let mut lua = Lua::core();
    let executor = lua
        .try_enter(|ctx| {
            let closure = Closure::load(ctx, None, source.as_bytes())?;
            Ok(ctx.stash(Executor::start(ctx, closure.into(), ())))
        })
        .ok()?;
    Some(lua.execute::<i64>(&executor).expect("a source that compiles runs"))
}

/// Each form is right with few locals, an error with too many, and never a panic between.
#[test]
fn the_last_registers_are_used_or_refused() {
    let forms = [
        "do return 7 end",
        "if l1 then return end return 7",
        "local x = {{{{{{{{}}}}}}}} return 7",
        "local x, y, z return x == nil and y == nil and z == nil and 7 or 0",
        "return (select(3, 5, 6, l1 == nil and 7 or 0, 8))",
        "return select('#', 1, 2, 3, 4, 5, 6, 7)",
        "local t = {1, 2, 3, 4, 5, 6, 7} return #t",
        "local x, y = 3, 7 x, y = y, x return x",
        "local t, x = {}, 7 t.a, t[x], x = x, t return t.a",
        "for i = 7, 9 do return i end",
        "for _, v in pairs({7}) do return v end",
        "local function f() return l1 end return f() or 7",
    ];
    for form in forms {
        let counts = (1..=260).map(|count| {
            let locals: String = (1..=count).map(|i| format!("local l{i}\n")).collect();
            run(&format!("{locals}{form}"))
        });
        let counts: Vec<_> = counts.collect();
        let fits = counts.iter().take_while(|got| got.is_some()).count();
        assert!((235..=256).contains(&fits), "{form}: {fits} locals fit");
        assert!(counts[..fits].iter().all(|got| *got == Some(7)), "{form}");
        assert!(counts[fits..].iter().all(|got| got.is_none()), "{form}");
    }
}

/// Deep sources are an error before they fill the stack of the host.
#[test]
fn a_deep_source_is_refused() {
    let forms = [("{", "}"), ("(", ")"), ("function() return ", " end"), ("- ", "")];
    for (open, close) in forms {
        let nested = |depth: usize| {
            let source = format!("local x = {}1{} return 7", open.repeat(depth), close.repeat(depth));
            run(&source)
        };
        assert_eq!(nested(40), Some(7), "{open}");
        assert_eq!(nested(100_000), None, "{open}");
    }
}
