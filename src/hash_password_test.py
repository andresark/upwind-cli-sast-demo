"""Colocated test file.

Upwind SAST does not scan folders named test/ or tests/.
This file sits next to application code, and its name matches *_test.py.
The weak password hash is CWE-916, which the scanner can mark in the Note
column as a likely false positive with reason test_code.
"""

import hashlib


def test_hash_password_uses_md5():
    password = "demo-password"
    digest = hashlib.md5(password.encode("utf-8")).hexdigest()
    assert len(digest) == 32
