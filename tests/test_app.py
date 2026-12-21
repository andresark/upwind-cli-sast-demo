"""Tests in a tests/ folder.

Official docs say SAST does not scan test/ or tests/.
This file repeats the weak password hash. A full-repo scan should not
report it. The colocated file src/hash_password_test.py is the one that
can appear, with a Note.
"""

import hashlib


def test_hash_password_is_hex():
    password = "FAKE_DEMO_PASSWORD"
    digest = hashlib.md5(password.encode("utf-8")).hexdigest()
    assert len(digest) == 32
