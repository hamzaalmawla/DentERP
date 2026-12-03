/* The floor-plan editor (P1.5b, DB-23). Plain JavaScript, no build step.
 * Chairs are tiles in a CSS grid; a tile is dragged to another cell (two tiles swap), its
 * label is typed in place, and Save sends the grid size and every chair's label and cell. */
(function () {
  "use strict";
  var data = JSON.parse(document.getElementById("floor-plan-data").textContent);
  var grid = document.getElementById("floor-plan-grid");
  var rowsInput = document.getElementById("floor-plan-rows");
  var colsInput = document.getElementById("floor-plan-cols");
  var form = document.getElementById("floor-plan-form");
  var editable = grid.dataset.editable === "1";
  var chairs = data.chairs.slice().sort(function (a, b) { return a.number - b.number; });

  function size() {
    return {
      rows: Math.max(1, parseInt(rowsInput.value, 10) || 1),
      cols: Math.max(1, parseInt(colsInput.value, 10) || 1),
    };
  }

  // Chairs with no cell, or outside a smaller grid, go to the first free cells in number order.
  function place() {
    var s = size();
    var taken = {};
    chairs.forEach(function (c) {
      if (c.row && c.col && c.row <= s.rows && c.col <= s.cols && !taken[c.row + ":" + c.col]) {
        taken[c.row + ":" + c.col] = c;
      } else {
        c.row = null;
        c.col = null;
      }
    });
    chairs.forEach(function (c) {
      if (c.row) return;
      for (var r = 1; r <= s.rows + 30 && !c.row; r++) {
        for (var k = 1; k <= s.cols; k++) {
          if (!taken[r + ":" + k]) { c.row = r; c.col = k; taken[r + ":" + k] = c; break; }
        }
      }
    });
  }

  function chairAt(r, k) {
    return chairs.filter(function (c) { return c.row === r && c.col === k; })[0];
  }

  function render() {
    place();
    var s = size();
    var rows = Math.max(s.rows, Math.max.apply(null, chairs.map(function (c) { return c.row || 1; }).concat([1])));
    grid.innerHTML = "";
    grid.style.gridTemplateColumns = "repeat(" + s.cols + ", minmax(6.5rem, 1fr))";
    for (var r = 1; r <= rows; r++) {
      for (var k = 1; k <= s.cols; k++) {
        grid.appendChild(cell(r, k, r > s.rows));
      }
    }
  }

  function cell(r, k, outside) {
    var el = document.createElement("div");
    el.className = "spu-cell" + (outside ? " spu-cell-outside" : "");
    el.dataset.row = r;
    el.dataset.col = k;
    var chair = chairAt(r, k);
    if (chair) el.appendChild(tile(chair));
    if (editable) {
      el.addEventListener("dragover", function (e) { e.preventDefault(); el.classList.add("spu-drop"); });
      el.addEventListener("dragleave", function () { el.classList.remove("spu-drop"); });
      el.addEventListener("drop", function (e) {
        e.preventDefault();
        var moved = chairs.filter(function (c) { return String(c.id) === e.dataTransfer.getData("text/plain"); })[0];
        if (!moved) return;
        var other = chairAt(r, k);
        if (other && other !== moved) { other.row = moved.row; other.col = moved.col; }
        moved.row = r;
        moved.col = k;
        render();
      });
    }
    return el;
  }

  function tile(chair) {
    var el = document.createElement("div");
    el.className = "spu-tile " + (chair.in_service ? "spu-available" : "spu-out_of_service");
    el.draggable = editable;
    el.addEventListener("dragstart", function (e) { e.dataTransfer.setData("text/plain", String(chair.id)); });
    var number = document.createElement("span");
    number.className = "spu-tile-number";
    number.textContent = grid.dataset.chairWord + " " + chair.number;
    el.appendChild(number);
    if (editable) {
      var input = document.createElement("input");
      input.type = "text";
      input.maxLength = 20;
      input.value = chair.label;
      input.placeholder = grid.dataset.labelPlaceholder;
      input.className = "spu-tile-input";
      input.addEventListener("input", function () { chair.label = input.value; });
      el.appendChild(input);
    } else {
      var label = document.createElement("strong");
      label.textContent = chair.label || String(chair.number);
      el.appendChild(label);
    }
    return el;
  }

  rowsInput.addEventListener("change", render);
  colsInput.addEventListener("change", render);
  form.addEventListener("submit", function () {
    document.getElementById("floor-plan-placements").value = JSON.stringify(
      chairs.map(function (c) { return { id: c.id, label: c.label, row: c.row, col: c.col }; })
    );
  });
  render();
})();
