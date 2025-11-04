# IT — Delphi Structure & Payload Framework

**IT** is a lightweight Delphi library that models **arbitrary hierarchical data** (objects, arrays, trees) and converts it to/from payloads.  
It is designed to be **format-agnostic** (JSON, XML, CSV, INI, binary, …). **Today JSON is fully supported** (generate + parse). More payloads can be plugged in via clean interfaces.

> Use it as a **standalone library** in your projects *or* as a **core module** inside a larger system.

---

## ✨ Highlights

- **Universal data model**: represent any tree/array/value structure.
- **JSON support (today)**: serialize/deserialize between IT structures and JSON.
- **Pluggable payloads**: add new readers/writers without touching your model code.
- **Typed accessors**: convenient getters/setters for strings, numbers, booleans, dates.
- **Traversal & transform**: visit, map, and reshape subtrees.
- **Small & Delphi-native**: no external deps; interface-first design.

---

## 📦 Units (overview)

| Unit | Purpose |
|------|--------|
| `ucModelBase.pas` | Core abstractions for nodes, arrays, trees, visitors, and payload interfaces. |
| `ucModelIT.pas` | IT concrete model (object/array/value nodes), helpers and typed access. |
| `ucModelCad.pas` | “Cadastro” utilities/patterns built on the model (common CRUD-ish helpers / schemas). |
| `utstIT.pas` | Example/tests showing construction, JSON round-trip, and typical operations. |

---

## 🧠 Architecture (at a glance)

```
                          +----------------------+
                          |   Payload Interfaces |
                          |  - IItReader         |
    +----------------+    |  - IItWriter         |    +----------------------+
    |  IT Model      |<---+  - IItJsonReader     +--->|  JSON (implemented)  |
    |  (Nodes/Tree)  |    |  - IItJsonWriter     |    +----------------------+
    +----------------+    |  - IItXmlWriter ...  |    +----------------------+
          ^               +----------^-----------+    |  Others (planned)    |
          |                          |                |  XML / CSV / INI ... |
          |                  plugs via interfaces     +----------------------+
    +-----------+
    |  Your App |
    +-----------+
```

---

## 🚀 Quick Start

1) **Add the units** to your project search path (or install as a package).
2) **Use the model API** to build trees and arrays.
3) **Serialize/parse** using the JSON adapter.


---

## 📌 Roadmap

- ✅ JSON parse/emit  
- ⬜ XML writer/reader  
- ⬜ CSV/INI adapters  
- ⬜ Binary/MessagePack/CBOR adapters  
- ⬜ Schema/validation hooks  
- ⬜ Visitors/iterators with filters & projections  
- ⬜ Pretty-printing & canonical ordering options

---

## 📄 License

MIT License — see LICENSE file for details.
