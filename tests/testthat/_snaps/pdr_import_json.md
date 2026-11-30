# schema 1.0 coordinates outside the canvas give a placeholder

    Code
      res <- pdr_import_json(c(bad, new_fixture("1.0_pen.json")))
    Condition
      Warning in `value[[3L]]()`:
      File could not be read as paindraw JSON schema 1.0 (stroke 3 has point [625, 20] outside canvas bounds (0 <= x <= 624, 0 <= y <= 720)): <file>

---

    Code
      res <- pdr_import_json(c(bad, new_fixture("1.0_pen.json")))
    Condition
      Warning in `value[[3L]]()`:
      File could not be read as paindraw JSON schema 1.0 (stroke 3 has point [10, 721] outside canvas bounds (0 <= x <= 624, 0 <= y <= 720)): <file>

---

    Code
      res <- pdr_import_json(c(bad, new_fixture("1.0_pen.json")))
    Condition
      Warning in `value[[3L]]()`:
      File could not be read as paindraw JSON schema 1.0 (stroke 3 has point [-1, 20] outside canvas bounds (0 <= x <= 624, 0 <= y <= 720)): <file>

---

    Code
      res <- pdr_import_json(c(bad, new_fixture("1.0_pen.json")))
    Condition
      Warning in `value[[3L]]()`:
      File could not be read as paindraw JSON schema 1.0 (stroke 3 has point [10, -1] outside canvas bounds (0 <= x <= 624, 0 <= y <= 720)): <file>

