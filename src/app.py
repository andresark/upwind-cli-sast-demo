"""Intentionally vulnerable demo handlers.

These patterns exist so an Upwind SAST scan has findings to show.
They are not a runnable service and must not be deployed.
Placeholders below are fake and are not credentials.

Taint rules in this demo look for request data from Flask, Django,
or FastAPI. A plain function argument is not treated as a request source.
"""

import hashlib
import os
import pickle
import sqlite3
import ssl
import urllib.request

from Crypto.Cipher import AES
from flask import Flask, request, render_template_string
from lxml import etree

app = Flask(__name__)

# Fake placeholder. Not a real key.
DEMO_AES_KEY = b"0123456789abcdef"


@app.get("/user")
def find_user():
    """SQL injection: Flask request data concatenated into a query."""
    username = request.args["name"]
    conn = sqlite3.connect(":memory:")
    cursor = conn.cursor()
    query = "SELECT id, name FROM users WHERE name = '" + username + "'"
    return str(cursor.execute(query).fetchall())


@app.get("/ping")
def ping_host():
    """OS command injection: Flask request data passed to a shell."""
    host = request.args["host"]
    os.system("ping -c 1 " + host)
    return "ok"


@app.get("/invoice")
def read_invoice():
    """Path traversal: Flask request data used as a file path."""
    name = request.args["name"]
    with open("/var/demo/invoices/" + name, "r", encoding="utf-8") as handle:
        return handle.read()


@app.get("/greet")
def render_greeting():
    """Cross-site scripting: Flask request data returned as HTML."""
    name = request.args["name"]
    return "<h1>Hello " + name + "</h1>"


@app.get("/eval")
def run_expr():
    """Code injection: Flask request data passed to eval."""
    return str(eval(request.args["expr"]))


@app.get("/load")
def load_object():
    """Unsafe deserialization: Flask request body passed to pickle."""
    return str(pickle.loads(request.data))


@app.get("/template")
def render_template():
    """Template injection: Flask request data used as template source."""
    return render_template_string(request.args["tpl"])


@app.get("/fetch")
def fetch_partner():
    """SSRF: Flask request data used as an outbound URL."""
    url = request.args["url"]
    with urllib.request.urlopen(url) as response:
        return response.read()


def fetch_insecure() -> bytes:
    """TLS verification disabled."""
    context = ssl._create_unverified_context()
    with urllib.request.urlopen("https://example.invalid", context=context) as response:
        return response.read()


def hash_password(password: str) -> str:
    """Weak password hash."""
    return hashlib.md5(password.encode("utf-8")).hexdigest()


def encrypt_demo(data: bytes) -> bytes:
    """Broken cipher mode: AES in ECB."""
    cipher = AES.new(DEMO_AES_KEY, AES.MODE_ECB)
    return cipher.encrypt(data)


def parse_xml(data: bytes):
    """XML parser configured to resolve entities."""
    parser = etree.XMLParser(resolve_entities=True, no_network=False)
    return etree.fromstring(data, parser)
