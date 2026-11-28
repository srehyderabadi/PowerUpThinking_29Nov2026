# `rust-anything` Installation Guide

This guide covers installing [`erkamyaman/rust-anything`](https://github.com/erkamyaman/rust-anything), its agent skill & MCP server, and the prerequisites for the Java-to-Rust Kubernetes demo.

---

## 1. Prerequisites (macOS)

You already have `cargo`, `rustc`, `k3d`, `kubectl`, `docker`, and `k6` installed.  
For `rust-anything` to run and record the **Java** app locally, install JDK 21 and Maven:

```zsh
brew install openjdk@21 maven
```

Ensure JDK 21 is on your `PATH`:

```zsh
export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"
java -version
mvn -version
```

*(Optional)* Check `k6` and `k3d`:

```zsh
k6 version
k3d cluster list
```

---

## 2. Install the `rust-anything` CLI

Choose **one** of the following:

### Option A: Cargo (recommended since `cargo` is installed)

```zsh
cargo install rust-anything
```

Ensure `~/.cargo/bin` is on your `PATH`:

```zsh
echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.zshrc
export PATH="$HOME/.cargo/bin:$PATH"
```

### Option B: npm

```zsh
npm install -g rust-anything
```

Verify the installation:

```zsh
rust-anything --version
```

---

## 3. Install the Skill & MCP Server

### Option A: Automatic setup (Claude Code, Codex, Cursor, Gemini CLI, OpenCode)

```zsh
rust-anything setup
```

This registers the `rust-anything mcp` server and installs the `rust-anything` skill.

### Option B: Install the skill alone (works with Antigravity / `~/.agents/skills/`)

Using the `skills` CLI:

```zsh
npx skills add erkamyaman/rust-anything
```

Or install globally into `~/.agents/skills/rust-anything` (shared by Antigravity, Codex, Cursor, Gemini CLI, and OpenCode):

```zsh
git clone --depth 1 https://github.com/erkamyaman/rust-anything /tmp/rust-anything-repo
mkdir -p ~/.agents/skills
cp -R /tmp/rust-anything-repo/skills/rust-anything ~/.agents/skills/rust-anything
rm -rf /tmp/rust-anything-repo
```

### Option C: Verify everything with `doctor`

Run `setup` and `doctor` from any directory (e.g. `/Volumes/ga2_extcard/code/29_nov_demo/rust_magic`):

```zsh
rust-anything doctor
```

> **Note on working directory**: Global commands (`--version`, `setup`, `doctor`) work from any directory. Project migration commands (`analyze`, `app record`, `app front-door`, `app replay`, `app lift`, `gate`) must be run from the Java project root: `/Volumes/ga2_extcard/code/29_nov_demo/rust_magic/java-app`.

---

## 4. Update or Uninstall

```zsh
# Update
cargo install rust-anything
rust-anything setup

# Uninstall
rust-anything setup --remove
cargo uninstall rust-anything
rm -rf ~/.agents/skills/rust-anything
```
