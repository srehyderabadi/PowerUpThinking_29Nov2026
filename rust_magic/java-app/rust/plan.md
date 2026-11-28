# Rust migration plan: java-app (Java)

1 package, 2 source files (52 lines), 0 test files, 0 UI files, grouped into 1 unit.

| Ready | Caution | Blocked | Keep in source language |
| ---: | ---: | ---: | ---: |
| 0 | 0 | 1 | 0 |

## Start here

No unit is a safe first port yet. See the blocked units and dependencies below.

## Order by package

Packages come after the workspace packages they use. Inside a package, port by wave: a unit's imports are in earlier waves.

### 1. spring-boot-starter-parent (`.`, portable, 0 test files)

| Wave | Unit | Status | Lines | Readiness | Bridge | Main risks |
| ---: | --- | --- | ---: | ---: | --- | --- |
| 0 | `src/main/java/com/demo/rustmagic/` | blocked | 52 | 76 | JNI | String offsets and slicing (1); Null references (4) |

## Maven dependencies

| Package | Units | Rust | Fit | Note |
| --- | ---: | --- | --- | --- |
| `org.springframework` | 1 | axum | none | a framework is an application rewrite, not a port |

## Blocked

- `src/main/java/com/demo/rustmagic/`: `org.springframework` has no Rust equivalent.

## Risk guide

- **String offsets and slicing** (High): Rust slices strings at UTF-8 byte offsets that fall on character boundaries. Convert offsets from the source's indexing units as needed and test with non-ASCII text.
- **Integer width and overflow** (Medium): Python ints never overflow; C, Go and Java ints wrap or are undefined on overflow. Pick i64, i128 or a bignum crate deliberately, and use wrapping_* where the source wraps.
- **Null references** (Medium): Any reference may be null in the source: decide per parameter whether it is `Option` and what null means, instead of mapping every value to `Option`.

## Whole app

Shape: **server**.

| Entry point | Kind | Found from |
| --- | --- | --- |
| `src/main/java/com/demo/rustmagic/RustMagicApplication.java` | server | `SpringApplication.run` at src/main/java/com/demo/rustmagic/RustMagicApplication.java:9 |

### Every dependency

| Dependency | Declared | Used by | Rust | Fit | Note |
| --- | --- | --- | --- | --- | --- |
| `org.springframework.boot:spring-boot-starter-web` (also `org.springframework`) | yes | 1 | axum | none | a framework is an application rewrite, not a port |

### Pieces, in port order

- wave 0: `src/main/java/com/demo/rustmagic/` (52 lines)

### Decisions for the user

**D1** (shape): The app is a server, entered through src/main/java/com/demo/rustmagic/RustMagicApplication.java. Port every entry point, in that shape?

> Yes: an axum front door (`app front-door`) takes the server over first

**D2** (blocked src/main/java/com/demo/rustmagic/): src/main/java/com/demo/rustmagic/ is blocked: `org.springframework` has no Rust equivalent. Rework that part in Rust, or keep the unit outside?

> Research the blocker first; then port it with the piece that uses it

**D3** (dependency org.springframework.boot:spring-boot-starter-web): No crate does what org.springframework.boot:spring-boot-starter-web does (used by 1 unit; a framework is an application rewrite, not a port). Reimplement what the app uses, or drop the feature?

> Reimplement only the part the app uses, proved by its recorded cases

