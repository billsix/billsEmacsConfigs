# Java port: can the CLI use a lambda instead of `implements Callable`?

**Status:** proposed — needs go-ahead

**Priority:** 6

**Difficulty:** 3

**Created:** 2026-07-09

## Question (Bill)

`java/src/main/java/texexptopng/Main.java` is a class that `implements
Callable<Integer>` (picocli's standard style). `Callable` is a **functional
interface**, so in the abstract it *can* be written as a **lambda expression**
(the "newer way" vs an anonymous inner class). Can the Java port be restructured
to use a lambda rather than a class implementing `Callable`?

## The catch

Not directly, because of how **picocli** works: it binds `@Option`/`@Parameters`
to **fields (or method parameters) of the command object** via reflection, then
calls `call()`. A bare lambda —

```java
Callable<Integer> cmd = () -> { ... };
```

— has nowhere to hang the annotated option fields, and picocli can't inject the
parsed values into a lambda's captured variables. So you can't replace the whole
annotated command with a lambda while keeping picocli's declarative binding.

## Options to explore

1. **picocli `@Command`-annotated method** (recommended to evaluate first). Drop
   the `Callable` class; put the options as annotated **method parameters** and
   the logic in the method body:
   ```java
   @Command(name = "texExpToPng")
   static int run(@Option(names={"-e","--exp"}) String exp,
                  @Option(names={"-s","--size"}) int size, ...) { ... }
   ```
   `new CommandLine(...).execute(args)` invokes it. No `Callable`, no class —
   closer to the "just a function" feel, though still not literally a lambda.
2. **Record of options + a `Function`/lambda for the logic.** Bind options to a
   `record Options(...)` (picocli supports constructor/record binding), then run
   the work through a `Function<Options,Integer>` lambda or a method reference.
   Keeps a lambda in the picture while letting picocli do the parsing.
3. **Keep `implements Callable`** but note that the *lambda you can't avoid* is
   fine — this is picocli's idiomatic form. (Baseline; do nothing.)

## Plan

- [ ] Prototype option 1 (`@Command` method) and see if it reads cleaner.
- [ ] If a genuine lambda is wanted, prototype option 2 (record + `Function`).
- [ ] Pick one; keep `make example` rendering (verify nested). Update `java/`
      source + `java/CLAUDE.md`.

## Note

- If the goal is purely "use modern Java functional style," option 1 removes the
  `Callable` boilerplate with the least churn. A *true* lambda for the command
  body (option 2) is possible but adds an options record + wiring — more code,
  not less.
