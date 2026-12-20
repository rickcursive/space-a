(function () {
  var canvas = document.getElementById("game");
  var ctx = canvas.getContext("2d");

  var palette = {
    empty: "#1b2233",
    debris: "#5a6478",
    fuel: "#e0a030",
    oxygen: "#3fb6d8",
    station: "#c8d4e8",
  };

  var app = Elm.Main.init({ node: document.getElementById("app") });

  var lastView = null;

  function tileAt(clientX, clientY) {
    if (!lastView) {
      return null;
    }
    var rect = canvas.getBoundingClientRect();
    var s = lastView.tileSize;
    var x = (clientX - rect.left) / lastView.scale;
    var y = (clientY - rect.top) / lastView.scale;
    var cols = Math.floor(lastView.width / s);
    var rows = Math.floor(lastView.height / s);
    var col = Math.floor(x / s);
    var row = Math.floor(y / s);
    if (col < 0 || row < 0 || col >= cols || row >= rows) {
      return null;
    }
    return { col: col, row: row };
  }

  canvas.addEventListener("pointermove", function (e) {
    if (e.pointerType !== "mouse") {
      return;
    }
    app.ports.tileHover.send(tileAt(e.clientX, e.clientY));
  });

  canvas.addEventListener("pointerleave", function () {
    app.ports.tileHover.send(null);
  });

  canvas.addEventListener("click", function (e) {
    var pos = tileAt(e.clientX, e.clientY);
    if (pos) {
      app.ports.tileTap.send(pos);
    }
  });

  var lastRect = null;

  function sendCanvasRect() {
    var rect = canvas.getBoundingClientRect();
    var next = {
      left: Math.round(rect.left),
      top: Math.round(rect.top),
      width: Math.round(rect.width),
      height: Math.round(rect.height),
    };
    if (
      lastRect &&
      lastRect.left === next.left &&
      lastRect.top === next.top &&
      lastRect.width === next.width &&
      lastRect.height === next.height
    ) {
      return;
    }
    lastRect = next;
    app.ports.canvasRect.send(next);
  }

  window.addEventListener("resize", sendCanvasRect);
  window.addEventListener("scroll", sendCanvasRect);

  app.ports.draw.subscribe(function (view) {
    lastView = view;
    canvas.width = view.width;
    canvas.height = view.height;
    canvas.style.width = view.width * view.scale + "px";
    canvas.style.height = view.height * view.scale + "px";
    sendCanvasRect();
    ctx.imageSmoothingEnabled = false;
    ctx.fillStyle = "#05060a";
    ctx.fillRect(0, 0, view.width, view.height);

    var s = view.tileSize;
    view.tiles.forEach(function (t) {
      if (t.vis === "unseen") {
        return;
      }
      var x = t.col * s;
      var y = t.row * s;
      ctx.fillStyle = palette[t.kind] || palette.empty;
      ctx.fillRect(x, y, s - 1, s - 1);
    });

    // overlays
    if (view.interactive) {
      ctx.fillStyle = "#7fd8ff";
      view.borders.forEach(function (b) {
        var x = b.col * s;
        var y = b.row * s;
        if (b.side === "top") {
          ctx.fillRect(x, y, s, 1);
        } else if (b.side === "right") {
          ctx.fillRect(x + s - 1, y, 1, s);
        } else if (b.side === "bottom") {
          ctx.fillRect(x, y + s - 1, s, 1);
        } else if (b.side === "left") {
          ctx.fillRect(x, y, 1, s);
        }
      });

      ctx.fillStyle = "rgba(200, 212, 232, 0.22)";
      view.queuePath.forEach(function (p) {
        ctx.fillRect(p.col * s, p.row * s, s - 1, s - 1);
      });

      ctx.fillStyle = "rgba(127, 216, 255, 0.32)";
      view.hoverPath.forEach(function (p) {
        ctx.fillRect(p.col * s, p.row * s, s - 1, s - 1);
      });

      if (view.target) {
        ctx.strokeStyle = "#f4f8ff";
        ctx.lineWidth = 2;
        ctx.strokeRect(
          view.target.col * s + 2,
          view.target.row * s + 2,
          s - 5,
          s - 5
        );
      }
    }

    // ship at the viewport centre
    var cols = Math.floor(view.width / s);
    var rows = Math.floor(view.height / s);
    var sx = Math.floor(cols / 2) * s + 4;
    var sy = Math.floor(rows / 2) * s + 4;
    ctx.fillStyle = "#f4f8ff";
    ctx.fillRect(sx, sy, 8, 8);
    ctx.fillStyle = "#7fd8ff";
    ctx.fillRect(sx + 3, sy + 1, 2, 2);
  });
})();
