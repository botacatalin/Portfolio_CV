import json

from flask import Flask, render_template

app = Flask(__name__)

with app.open_resource("portfolio.json") as source:
    portfolio = json.load(source)


@app.get("/")
def index():
    return render_template("index.html", **portfolio)


if __name__ == "__main__":
    app.run(port=5005)
