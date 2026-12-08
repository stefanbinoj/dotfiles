## Tools

- **CRITICAL**: NEVER use sed/cat to read a file or a range of a file. Always use the read tool.
- When reading a file in full, do not use 'offset' or 'limit'.
- Use `rg` for fast text search across files (prefer over `grep` for plain string searches).
- Use `fd` for file finding (prefer over `find` for file/path lookup).
- Use `jq` for parsing and transforming JSON.
- Use `ast-grep` for syntax-aware code search (use instead of `grep` when structure matters).
