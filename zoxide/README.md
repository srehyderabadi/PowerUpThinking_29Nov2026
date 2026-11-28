# Zoxide Live Demo — Smarter `cd` in Rust

The [`zoxide/`](./zoxide) directory contains **401 folders** (12 months × calendar days, plus 6 deeply nested SRE-themed paths) designed to demonstrate how [`zoxide`](https://github.com/ajeetdsouza/zoxide) eliminates long `cd` chains and path memorization.

---

## 1. Prerequisites & Shell Setup

```zsh
# Install zoxide, fzf (for interactive mode `zi`), and erdtree (Rust `tree` alternative)
brew install zoxide fzf erdtree

# Add to ~/.zshrc (or run in current shell for the demo)
eval "$(zoxide init zsh)"
```

---

## 2. Pre-Seed the Demo Folders

`zoxide` learns directories as you `cd`/`z` into them. To pre-load all 401 folders before your talk, run this from `/Volumes/ga2_extcard/code/29_nov_demo`:

```zsh
find "$(pwd)/zoxide" -type d -exec zoxide add {} +
```

*(Tip: If you want to show `zoxide` learning live instead, skip this step and `cd` into one or two deep paths first.)*

---

## 3. Live Demo Script

### Step 0: Visualize the Folder Structure with `erdtree` (`erd`)
Before navigating, show the audience the 401-folder layout using `erd` (a fast Rust `tree` replacement):
```zsh
# Compact 2-level overview (months + days)
erd --dirs-only --level 2 zoxide

# Full directory tree (including the deep SRE folders)
erd --dirs-only zoxide
```

### Step 1: Show the Pain of Traditional `cd`
```zsh
cd zoxide/11-november/day-29/oncall-survival/pagerduty-at-3am/k8s-crashloopbackoff/coffee-driven-debugging
pwd
```
Return to the root:
```zsh
cd /Volumes/ga2_extcard/code/29_nov_demo
```

### Step 2: Jump Straight to Deep Folders with One Keyword (`z`)
```zsh
# Jump 7 levels deep without typing the full path
z blameless
# -> .../zoxide/01-january/day-15/incident-response/sev1-coffee-outage/who-pushed-on-friday/blameless-postmortem

z yaml
# -> .../zoxide/07-july/day-04/deployment-pipelines/works-on-my-machine/yaml-indentation-hell

z uptime
# -> .../zoxide/05-may/day-21/chaos-engineering/prod-is-my-staging/delete-random-pod/pray-to-the-uptime-gods

z intern
# -> .../zoxide/09-september/day-19/sre-runbooks/error-budget-bankrupt/dns-is-always-to-blame/blame-the-intern
```

### Step 3: Multi-Keyword Filtering (Handling Duplicate Folder Names)
Every month has a `day-15` folder. Combine keywords to jump directly to the right one:
```zsh
z nov day-29
# -> .../zoxide/11-november/day-29

z jan day-15
# -> .../zoxide/01-january/day-15
```

### Step 4: Interactive Selection with `zi` (`fzf`)
When multiple folders match a keyword (like `day-15` or `coffee`), `zi` opens an interactive fuzzy finder:
```zsh
zi day-15
# Pick between 01-january/day-15, 02-february/day-15, ..., 12-december/day-15

zi coffee
# Pick between sev1-coffee-outage and coffee-driven-debugging
```

### Step 5: Bonus Tips to Mention
- **Jump back** to the previous directory: `z -`
- **Inspect frecency scores** in the database: `zoxide query -ls | head -n 15`
- **Tab completion**: Type `z pager<TAB>` to autocomplete or preview matches.

---

## 4. Deep Demo Paths Reference

| Keyword Ideas | Full Relative Path |
| :--- | :--- |
| `blameless`, `friday`, `postmortem` | `zoxide/01-january/day-15/incident-response/sev1-coffee-outage/who-pushed-on-friday/blameless-postmortem` |
| `prometheus`, `alert`, `turn-it-off` | `zoxide/03-march/day-08/observability-stack/prometheus-on-fire/alert-fatigue-central/turn-it-off-and-on-again` |
| `chaos`, `pod`, `uptime` | `zoxide/05-may/day-21/chaos-engineering/prod-is-my-staging/delete-random-pod/pray-to-the-uptime-gods` |
| `yaml`, `ship-it`, `works-on-my-machine` | `zoxide/07-july/day-04/deployment-pipelines/works-on-my-machine/yaml-indentation-hell/ship-it-anyway` |
| `dns`, `budget`, `intern` | `zoxide/09-september/day-19/sre-runbooks/error-budget-bankrupt/dns-is-always-to-blame/blame-the-intern` |
| `pagerduty`, `crashloop`, `coffee` | `zoxide/11-november/day-29/oncall-survival/pagerduty-at-3am/k8s-crashloopbackoff/coffee-driven-debugging` |
