# Committing

I sign every commit with a YubiKey, so never run `git commit` yourself. When a
change needs committing:

1. Stage only the files that belong to the change, by path (no `git add -A`).
2. Overwrite `/tmp/commit-msg.txt` with the full commit message.
3. Stop and tell me it is ready. I check it and run
   `git commit -F /tmp/commit-msg.txt`.

Do not continue with other work until I say the commit is done. If the work
needs several commits, do them one at a time, stopping after each.

# Commit message format

```
type(scope): short summary

Why the change was needed, then what it does.

- area: detail, when there are several separate changes

Co-Authored-By: <model name> <noreply@anthropic.com>
```

- Type: `feat`, `fix`, `refactor` or `chore`.
- Scope: the module, app or host that changed, such as `neovim`, `sops` or
  `laptop`. Leave it out when the change spans the whole repo.
- Summary: imperative, lowercase first word (except names), no full stop, and
  about 70 characters at most for the whole line.
- Body: plain, full sentences wrapped at 72 columns. For a fix, explain what
  was broken and why. Mention side effects, and say so when there is no
  functional change. Skip the body when the summary says it all.
- Use bullets only for several separate changes, not to repeat the prose.
- Keep the `Co-Authored-By` line when you helped write the change.
- A commit that only updates `flake.lock` is just `update flake`.
