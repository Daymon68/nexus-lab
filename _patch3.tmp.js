const fs = require("fs");
const path = require("path");
const p = path.join(__dirname, "script.js");
let t = fs.readFileSync(p, "utf8");
const CR = "\r\n";

function replaceUnique(tpl, oldStr, newStr, tag) {
  const count = tpl.split(oldStr).length - 1;
  if (count !== 1) throw new Error(tag + ": expected 1 occurrence, got " + count);
  return tpl.replace(oldStr, newStr);
}

// 1. Защита позиции модалки при добавлении сообщения в чат
const oldA = "  log.scrollTop = log.scrollHeight;";
const newA = [
  "  log.scrollTop = log.scrollHeight;",
  "  var mw = document.querySelector(\".modal-window\");",
  "  if (mw) { var keepTop = mw.scrollTop; requestAnimationFrame(function () { mw.scrollTop = keepTop; }); }"
].join(CR);
t = replaceUnique(t, oldA, newA, "anchorA");

// 2. Запрет фокуса кнопок станции (браузерный автофокус дёргает окно модалки)
const oldB = "  }, 300);";
const newB = [
  "  }, 300);",
  "  var ncStation = box.querySelector(\".nc-station\");",
  "  if (ncStation) {",
  "    ncStation.addEventListener(\"mousedown\", function (e) {",
  "      if (e.target.closest && e.target.closest(\"button\")) e.preventDefault();",
  "    });",
  "  }"
].join(CR);
t = replaceUnique(t, oldB, newB, "anchorB");

fs.writeFileSync(p, t, "utf8");
console.log("PATCH ANTIJUMP OK");