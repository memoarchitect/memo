---
tools: patch
---
`memo validate` works with SysIDE when a project names its own `syside.toml`. SysIDE left out that file's list of folders, and a model with anatomy stopped with thousands of errors. An upgrade also adds the folders of the packages it installs to the list.
