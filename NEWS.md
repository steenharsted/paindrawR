# paindrawR 0.1.1

* `pdr_import_json()` now rejects schema 1.0 drawings with coordinates outside the canvas. Coordinates must satisfy `0 <= x <= width` and `0 <= y <= height`.
