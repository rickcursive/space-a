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

  app.ports.draw.subscribe(function (view) {
    canvas.width = view.width;
    canvas.height = view.height;
    canvas.style.width = view.width * view.scale + "px";
    canvas.style.height = view.height * view.scale + "px";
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
