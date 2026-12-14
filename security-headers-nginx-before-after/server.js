const express = require("express");
const helmet = require("helmet");

const useHelmet = process.argv[2] === "helmet";
const port = Number(process.argv[3] || 3000);
const app = express();

if (useHelmet) {
  app.use(helmet());
}

app.get("/", (req, res) => {
  res.send("<h1>lab</h1>");
});

app.listen(port, "127.0.0.1", () => {
  console.log(`listening on 127.0.0.1:${port} helmet=${useHelmet}`);
});
