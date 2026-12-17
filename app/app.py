"""Small web app used to practice running multi-container setups with Docker.

It counts page visits and stores a short list of notes in Redis, so you can
see data survive container restarts when Redis uses a named volume.
"""
import os
import socket

from flask import Flask, jsonify, redirect, render_template_string, request, url_for
import redis

app = Flask(__name__)

cache = redis.Redis(
    host=os.environ.get("REDIS_HOST", "redis"),
    port=int(os.environ.get("REDIS_PORT", "6379")),
    decode_responses=True,
)

PAGE = """
<!doctype html>
<title>Docker Notes</title>
<h1>Docker Notes</h1>
<p>This page has been viewed <strong>{{ visits }}</strong> times.</p>
<p>Served by container <code>{{ host }}</code></p>
<form method="post" action="{{ url_for('add_note') }}">
  <input name="note" placeholder="Add a note" required maxlength="200">
  <button type="submit">Save</button>
</form>
<ul>
{% for n in notes %}<li>{{ n }}</li>{% endfor %}
</ul>
"""


@app.route("/")
def index():
    visits = cache.incr("visits")
    notes = cache.lrange("notes", 0, 19)
    return render_template_string(PAGE, visits=visits, notes=notes, host=socket.gethostname())


@app.route("/notes", methods=["POST"])
def add_note():
    note = request.form.get("note", "").strip()
    if note:
        cache.lpush("notes", note[:200])
    return redirect(url_for("index"))


@app.route("/health")
def health():
    try:
        cache.ping()
        return jsonify(status="ok", redis="up")
    except redis.exceptions.ConnectionError:
        return jsonify(status="degraded", redis="down"), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
