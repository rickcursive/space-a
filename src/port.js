(function () {
  var canvas = document.getElementById("game");
  var ctx = canvas.getContext("2d");

  var palette = {
    empty: "#1b2233",
    debris: "#0e141f",
  };

  var rockColors = {
    o: "#1a2130",
    l: "#9aa6bd",
    m: "#68738a",
    d: "#3d475c",
  };

  var rockMasks = [
    [
      "................",
      "................",
      ".....oooooo.....",
      "...oollmmmoo....",
      "..ollllmmmmmo...",
      ".olllmmmmmmddo..",
      ".olmmmmmmdddo...",
      "..ommmmmmdddoo..",
      "..ommmmmddddo...",
      "...ommmmdddo....",
      "...ommmddddoo...",
      "....omdddddo....",
      "....omddddo.....",
      ".....oddoo......",
      "......oo........",
      "................",
    ],
    [
      "................",
      "......oooo......",
      "....oollmmoo....",
      "...ollllmmmoo...",
      "..olllmmmmmmdo..",
      "..olmmmmmmmdddo.",
      ".olmmmmmmdddddo.",
      ".ommmmmmdddddo..",
      "..ommmmmddddo...",
      "..ommmmdddddo...",
      "...ommmddddo....",
      "...ommddddoo....",
      "....omdddoo.....",
      ".....oddoo......",
      "......oo........",
      "................",
    ],
    [
      "................",
      "................",
      "....oooo........",
      "...ollmmoo......",
      "..olllmmmoo.....",
      "..olllmmmmdo....",
      ".olllmmmmmmddo..",
      ".olmmmmmmmmddo..",
      "..ommmmmmddddoo.",
      "..ommmmmdddddo..",
      "...ommmddddoo...",
      "...ommdddddo....",
      "....omddddo.....",
      ".....oddoo......",
      "......oo........",
      "................",
    ],
  ];

  var oxygenColors = {
    o: "#0d3140",
    l: "#a6ecff",
    m: "#3fb6d8",
    d: "#24748d",
  };

  var oxygenMask = [
    "................",
    "...........oo...",
    "..........ollo..",
    ".........ollmmo.",
    ".........olmmdo.",
    "...oooo...omdo..",
    "..ollloo...oo...",
    ".olllmmdo.......",
    ".olllmmdo.......",
    ".olmmmmdo.......",
    ".ommmmddo..oo...",
    "..ommddo..ollo..",
    "...oooo...omdo..",
    "...........oo...",
    "................",
    "................",
  ];

  var fuelColors = {
    o: "#0f2a1c",
    l: "#7fc48f",
    m: "#3f8f5a",
    d: "#255c3c",
  };

  var fuelMask = [
    "................",
    "......oooo......",
    "......olmo......",
    ".....oooooo.....",
    "...ollllmmmdo...",
    "...ollllmmmdo...",
    "...ollllmmmdo...",
    "...oddddddddo...",
    "...ollllmmmdo...",
    "...ollllmmmdo...",
    "...ollllmmmdo...",
    "...ollllmmmdo...",
    "...ollllmmmdo...",
    "...oooooooooo...",
    "................",
    "................",
  ];

  var stationColors = {
    o: "#3a2c10",
    l: "#ffe9a0",
    m: "#e6c04a",
    d: "#a9862c",
  };

  var stationMask = [
    "................",
    "......oooo......",
    "....olllmmmo....",
    "...ollllmmmdo...",
    "..ollo.mm.oddo..",
    "..olo..mm..odo..",
    ".olo..oooo..odo.",
    ".olommolmommodo.",
    ".olommomdommodo.",
    ".olo..oooo..odo.",
    "..olo..mm..odo..",
    "..ollo.mm.oddo..",
    "...ollllmmmdo...",
    "....olllmmmo....",
    "......oooo......",
    "................",
  ];

  var shipMaskN = [
    "................",
    ".......oo.......",
    "......ollo......",
    "......olmo......",
    ".....olcclo.....",
    ".....olcclo.....",
    ".....olcclo.....",
    "....oolmmdoo....",
    "...olllmmmddo...",
    "..olllmrrrmmdo..",
    "..olllmrrrmmdo..",
    "..olllmmmmmmdo..",
    "...oolmmddddo...",
    ".....oooooo.....",
    "................",
    "................",
  ];

  var shipColors = {
    o: "#0e141f",
    l: "#ff9a8a",
    m: "#e0504a",
    d: "#9c2f33",
    c: "#7fd8ff",
    r: "#f4f8ff",
  };

  var flameFramesN = [
    [
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      ".......bb.......",
      "........a.......",
    ],
    [
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "......bbbb......",
      ".......aa.......",
    ],
  ];

  var flameColors = {
    a: "#ffd27a",
    b: "#f08a24",
  };

  function rotateMask(mask) {
    var n = mask.length;
    var out = [];
    for (var r = 0; r < n; r++) {
      var line = "";
      for (var c = 0; c < n; c++) {
        line += mask[n - 1 - c][r];
      }
      out.push(line);
    }
    return out;
  }

  function rotatedSet(mask) {
    var e = rotateMask(mask);
    var s = rotateMask(e);
    var w = rotateMask(s);
    return { N: mask, E: e, S: s, W: w };
  }

  var shipMasks = rotatedSet(shipMaskN);
  var flameMasks = {
    N: flameFramesN,
    E: flameFramesN.map(rotateMask),
    S: flameFramesN.map(function (f) {
      return rotateMask(rotateMask(f));
    }),
    W: flameFramesN.map(function (f) {
      return rotateMask(rotateMask(rotateMask(f)));
    }),
  };

  var arrowMasks = {
    E: [
      "..#....",
      "..##...",
      "..###..",
      "#######",
      "..###..",
      "..##...",
      "..#....",
    ],
    W: [
      "....#..",
      "...##..",
      "..###..",
      "#######",
      "..###..",
      "...##..",
      "....#..",
    ],
    N: [
      "...#...",
      "..###..",
      ".#####.",
      "#######",
      "..###..",
      "..###..",
      "..###..",
    ],
    S: [
      "..###..",
      "..###..",
      "..###..",
      "#######",
      ".#####.",
      "..###..",
      "...#...",
    ],
  };

  function drawMask(mask, colors, x, y) {
    for (var row = 0; row < mask.length; row++) {
      var line = mask[row];
      for (var col = 0; col < line.length; col++) {
        var color = colors[line[col]];
        if (color) {
          ctx.fillStyle = color;
          ctx.fillRect(x + col, y + row, 1, 1);
        }
      }
    }
  }

  function drawRock(x, y, variant) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    drawMask(rockMasks[variant % rockMasks.length], rockColors, x, y);
  }

  function drawOxygen(x, y) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    drawMask(oxygenMask, oxygenColors, x, y);
  }

  function drawFuel(x, y) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    drawMask(fuelMask, fuelColors, x, y);
  }

  function drawStation(x, y) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    drawMask(stationMask, stationColors, x, y);
  }

  function drawArrow(x, y, dir, color) {
    ctx.fillStyle = color;
    var mask = arrowMasks[dir];
    if (!mask) {
      return;
    }
    for (var row = 0; row < mask.length; row++) {
      var line = mask[row];
      for (var col = 0; col < line.length; col++) {
        if (line[col] === "#") {
          ctx.fillRect(x + 4 + col, y + 4 + row, 1, 1);
        }
      }
    }
  }

  var hudColors = {
    bg: "#0b1220",
    border: "#2a3a55",
    text: "#d7e3f4",
    muted: "#6e7a8c",
    button: "#28344c",
    buttonBorder: "#5a6478",
    buttonDisabled: "#1c2436",
    buttonDisabledText: "#465062",
    gaugeFill: "#7fd8ff",
    gaugeEmpty: "#1c2436",
    gaugeBorder: "#2a3a55",
    fuelFill: "#3f8f5a",
    oxygenFill: "#3fb6d8",
    menuBg: "#121826",
    menuBorder: "#7fd8ff",
    statusWon: "#7fffb0",
    statusLost: "#ff7f7f",
  };

  // 5x7 bitmap font, uppercase letters, digits and space.
  var font = {
    A: [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    B: ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    C: [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    D: ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    E: ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    F: ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    G: [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
    H: ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    I: ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####"],
    J: ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
    K: ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    L: ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    M: ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
    N: ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
    O: [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    P: ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    Q: [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    R: ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    S: [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    T: ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    U: ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    V: ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    W: ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
    X: ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    Y: ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    Z: ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
    "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": [".###.", "#....", "#....", "####.", "#...#", "#...#", ".###."],
    "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    "9": [".###.", "#...#", "#...#", ".####", "....#", "....#", ".###."],
    " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
    "-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
    ".": [".....", ".....", ".....", ".....", ".....", ".##..", ".##.."],
    ",": [".....", ".....", ".....", ".....", ".##..", ".##..", "..#.."],
    "!": ["..#..", "..#..", "..#..", "..#..", "..#..", ".....", "..#.."],
    "?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
    ":": [".....", ".##..", ".##..", ".....", ".##..", ".##..", "....."],
    "'": ["..#..", "..#..", ".....", ".....", ".....", ".....", "....."],
  };

  var CHAR_W = 5;
  var CHAR_H = 7;
  var CHAR_STEP = 6;

  function textWidth(text) {
    return text.length === 0 ? 0 : text.length * CHAR_STEP - 1;
  }

  function drawText(text, x, y, color) {
    ctx.fillStyle = color;
    var upper = text.toUpperCase();
    for (var i = 0; i < upper.length; i++) {
      var glyph = font[upper[i]];
      if (!glyph) {
        continue;
      }
      var gx = x + i * CHAR_STEP;
      for (var row = 0; row < CHAR_H; row++) {
        var line = glyph[row];
        for (var col = 0; col < CHAR_W; col++) {
          if (line[col] === "#") {
            ctx.fillRect(gx + col, y + row, 1, 1);
          }
        }
      }
    }
  }

  function wrapText(text, maxChars) {
    var rows = [];
    var rest = text.toUpperCase();
    while (rest.length > maxChars) {
      var cut = rest.lastIndexOf(" ", maxChars);
      if (cut <= 0) {
        cut = maxChars;
      }
      rows.push(rest.slice(0, cut));
      rest = rest.slice(cut).replace(/^ /, "");
    }
    rows.push(rest);
    return rows;
  }

  function drawPrompt(x, y, color) {
    ctx.fillStyle = color;
    ctx.fillRect(x, y, 5, 1);
    ctx.fillRect(x + 1, y + 1, 3, 1);
    ctx.fillRect(x + 2, y + 2, 1, 1);
  }

  function drawDialogueBox(w, f, layout) {
    var d = f.dialogue;
    var pad = 4;
    var maxChars = Math.max(1, Math.floor((w.width - pad * 2 + 1) / CHAR_STEP));
    var revealed = (d.text || "").toUpperCase().slice(0, d.revealed);
    var rows = wrapText(revealed, maxChars);
    var lineH = CHAR_H + 2;
    var top = layout.barY + Math.max(4, Math.floor((layout.hudH - rows.length * lineH) / 2));
    for (var i = 0; i < rows.length; i++) {
      var rx = Math.floor((w.width - textWidth(rows[i])) / 2);
      drawText(rows[i], Math.max(pad, rx), top + i * lineH, hudColors.text);
    }
    if (d.complete && d.promptOn) {
      var last = rows[rows.length - 1] || "";
      var px = Math.floor((w.width + textWidth(last)) / 2) + 4;
      if (px + 5 > w.width - pad) {
        px = w.width - pad - 5;
      }
      drawPrompt(px, top + (rows.length - 1) * lineH + 2, hudColors.menuBorder);
    }
  }

  function flashColor(base, progress) {
    // pulse between base and white over the flash duration
    var t = Math.sin(Math.PI * progress);
    return t > 0.5 ? "#f4f8ff" : base;
  }

  function drawCue(cue, s) {
    if (cue.kind === "bump") {
      // debris tile flash
      var pulse = Math.sin(Math.PI * cue.progress);
      ctx.fillStyle = "rgba(244, 248, 255, " + (0.15 + 0.55 * pulse).toFixed(3) + ")";
      ctx.fillRect(cue.x, cue.y, s - 1, s - 1);
    } else if (cue.kind === "scan") {
      // expanding ring over the 8 neighbours
      var r = 8 + Math.floor(cue.progress * s * 1.5);
      ctx.strokeStyle = "rgba(127, 216, 255, " + (1 - cue.progress).toFixed(3) + ")";
      ctx.lineWidth = 1;
      ctx.strokeRect(cue.x - r, cue.y - r, s + r * 2, s + r * 2);
    }
  }

  function drawSalvageCue(cue) {
    // ghost of the collected resource, rising and fading off the tile
    var fuel = cue.resource === "fuel";
    var mask = fuel ? fuelMask : oxygenMask;
    var colors = fuel ? fuelColors : oxygenColors;
    var rise = Math.floor(cue.progress * 8);
    var gx = Math.floor(cue.x);
    var gy = Math.floor(cue.y) - rise;
    ctx.globalAlpha = 1 - cue.progress;
    drawMask(mask, colors, gx, gy);
    ctx.globalAlpha = 1;
    drawText("+2", gx + 4, gy, fuel ? "#7fc48f" : "#a6ecff");
  }

  function drawButton(btn, colors) {
    ctx.fillStyle = btn.enabled ? colors.bg : colors.bgDisabled;
    ctx.fillRect(btn.x, btn.y, btn.w, btn.h);
    ctx.fillStyle = btn.enabled ? colors.border : colors.borderDisabled;
    ctx.fillRect(btn.x, btn.y, btn.w, 1);
    ctx.fillRect(btn.x, btn.y + btn.h - 1, btn.w, 1);
    ctx.fillRect(btn.x, btn.y, 1, btn.h);
    ctx.fillRect(btn.x + btn.w - 1, btn.y, 1, btn.h);
    var tx = btn.x + Math.floor((btn.w - textWidth(btn.label)) / 2);
    var ty = btn.y + Math.floor((btn.h - CHAR_H) / 2);
    drawText(btn.label, tx, ty, btn.enabled ? colors.text : colors.textDisabled);
  }

  function buttonColors() {
    return {
      bg: hudColors.button,
      bgDisabled: hudColors.buttonDisabled,
      border: hudColors.buttonBorder,
      borderDisabled: hudColors.gaugeBorder,
      text: hudColors.text,
      textDisabled: hudColors.buttonDisabledText,
    };
  }

  function menuColors() {
    return {
      bg: "#1a2740",
      bgDisabled: hudColors.buttonDisabled,
      border: hudColors.menuBorder,
      borderDisabled: hudColors.gaugeBorder,
      text: hudColors.text,
      textDisabled: hudColors.buttonDisabledText,
    };
  }

  function drawGauge(x, y, value, fillColor, cells) {
    var cellW = 4;
    var cellH = 6;
    var gap = 1;
    var filled = Math.max(0, Math.min(cells, value));
    for (var i = 0; i < cells; i++) {
      var cx = x + i * (cellW + gap);
      ctx.fillStyle = i < filled ? fillColor : hudColors.gaugeEmpty;
      ctx.fillRect(cx, y, cellW, cellH);
      ctx.fillStyle = hudColors.gaugeBorder;
      ctx.fillRect(cx, y, cellW, 1);
      ctx.fillRect(cx, y + cellH - 1, cellW, 1);
      ctx.fillRect(cx, y, 1, cellH);
      ctx.fillRect(cx + cellW - 1, y, 1, cellH);
    }
  }

  // Shared layout: used by drawing and pointer hit-testing.
  function hudLayout(w, f) {
    var hudH = f.hudHeight;
    var barY = w.height - hudH;
    var tall = hudH >= 64;
    var actions = f.hud.actions || [];
    var pad = 4;
    var gap = 2;
    var cells = w.width < 240 ? 6 : 10;
    var gaugeW = cells * 5 - 1;
    var bh = tall ? 24 : 12;
    var rowGap = 2;
    var minW = tall ? 24 : 0;

    // Top row: fuel gauge, oxygen gauge, salvage parts, turn counter (relative to block left).
    var topW = 0;
    var labelGap = w.width < 240 ? 3 : 4;
    var valueGap = w.width < 240 ? 4 : 8;
    var fuelLabel = 0;
    topW += textWidth("FUEL") + labelGap;
    var fuelGauge = topW;
    topW += gaugeW + labelGap;
    var fuelValue = topW;
    topW += textWidth(String(f.hud.fuel)) + valueGap;
    var o2Label = topW;
    topW += textWidth("O2") + labelGap;
    var o2Gauge = topW;
    topW += gaugeW + labelGap;
    var o2Value = topW;
    topW += textWidth(String(f.hud.oxygen)) + valueGap;
    var partsLabel = topW;
    topW += textWidth("SAL") + labelGap;
    var partsValue = topW;
    topW += textWidth(String(f.hud.parts)) + valueGap;
    var turnLabel = topW;
    topW += textWidth("TURN") + labelGap;
    var turnValue = topW;
    topW += textWidth(String(f.hud.turn));

    // Button rows: action buttons then undo/submit, wrapping when narrow.
    var all = actions.map(function (a) {
      return { label: a.label, enabled: a.enabled, extraGap: false };
    });
    all.push({ label: "Undo", enabled: f.hud.undoEnabled, extraGap: true });
    all.push({ label: "Submit", enabled: f.hud.submitEnabled, extraGap: false });

    var avail = Math.max(1, w.width - pad * 2);
    var rows = [[]];
    var rowW = 0;
    var buttons = [];
    var firstRowY = barY + (tall ? 14 : 16);
    for (var i = 0; i < all.length; i++) {
      var bw = Math.max(minW, textWidth(all[i].label) + 6);
      var need = (rows[rows.length - 1].length > 0 ? gap : 0) + (all[i].extraGap ? 2 : 0) + bw;
      if (rows[rows.length - 1].length > 0 && rowW + need > avail) {
        rows.push([]);
        rowW = 0;
      }
      if (rows[rows.length - 1].length > 0) {
        rowW += gap + (all[i].extraGap ? 2 : 0);
      }
      buttons.push({
        label: all[i].label,
        enabled: all[i].enabled,
        row: rows.length - 1,
        x: rowW,
        w: bw,
        h: bh,
      });
      rows[rows.length - 1].push(buttons[buttons.length - 1]);
      rowW += bw;
    }
    var buttonsW = 0;
    for (var r = 0; r < rows.length; r++) {
      buttonsW = Math.max(buttonsW, rows[r][rows[r].length - 1].x + rows[r][rows[r].length - 1].w);
    }
    for (var k = 0; k < buttons.length; k++) {
      buttons[k].y = firstRowY + buttons[k].row * (bh + rowGap);
    }

    // Slot row: queue slots then status text (relative to block left).
    var slotStart = textWidth("Q") + 4;
    var slotW = tall ? 14 : 12;
    var slotH = tall ? 12 : 10;
    var slotGap = 2;
    var slotsW = slotStart + f.hud.maxActions * (slotW + slotGap) - slotGap;
    var statusX = slotsW + 8;
    var statusW = textWidth(f.hud.status || "");
    var slotsRowW = statusW > 0 ? statusX + statusW : slotsW;

    var blockW = Math.max(topW, buttonsW, slotsRowW);
    var left = Math.max(pad, Math.floor((w.width - blockW) / 2));
    var slotY = firstRowY + rows.length * (bh + rowGap) - rowGap + 3;

    for (var b = 0; b < buttons.length; b++) {
      buttons[b].x += left;
    }
    return {
      barY: barY,
      hudH: hudH,
      left: left,
      buttons: buttons,
      topY: barY + 4,
      cells: cells,
      fuelLabelX: left + fuelLabel,
      fuelGaugeX: left + fuelGauge,
      fuelValueX: left + fuelValue,
      o2LabelX: left + o2Label,
      o2GaugeX: left + o2Gauge,
      o2ValueX: left + o2Value,
      partsLabelX: left + partsLabel,
      partsValueX: left + partsValue,
      turnLabelX: left + turnLabel,
      turnValueX: left + turnValue,
      slotLabelX: left,
      slotStart: left + slotStart,
      slotW: slotW,
      slotH: slotH,
      slotGap: slotGap,
      slotY: slotY,
      statusX: left + statusX,
    };
  }

  function screenLayout(world, frame) {
    var s = frame.screen;
    if (!s) {
      return null;
    }
    var tall = frame.hudHeight >= 64;
    var pad = tall ? 4 : 3;
    var gap = tall ? 4 : 2;
    var bh = tall ? 24 : 12;
    var minW = tall ? 24 : 0;
    var opts = s.buttons || [];
    var lines = s.lines || [];
    var titleW = textWidth(s.title || "");
    var lineW = 0;
    for (var i = 0; i < lines.length; i++) {
      lineW = Math.max(lineW, textWidth(lines[i]));
    }
    var widest = 0;
    for (var j = 0; j < opts.length; j++) {
      widest = Math.max(widest, textWidth(opts[j].label) + 6);
    }
    widest = Math.max(widest, minW);
    var lineH = CHAR_H + 2;
    var innerW = Math.max(titleW, lineW, widest);
    var contentH = CHAR_H + 6 + lines.length * lineH;
    if (opts.length > 0) {
      contentH += gap + opts.length * (bh + gap);
    }
    var boxW = innerW + pad * 2;
    var boxH = contentH + pad * 2;
    var x = Math.max(0, Math.floor((world.width - boxW) / 2));
    var y = Math.max(0, Math.floor((world.height - boxH) / 2));
    var buttons = [];
    var by = y + pad + CHAR_H + 6 + lines.length * lineH;
    if (opts.length > 0) {
      by += gap;
    }
    for (var k = 0; k < opts.length; k++) {
      buttons.push({
        label: opts[k].label,
        enabled: opts[k].enabled,
        x: x + pad + Math.floor((innerW - widest) / 2),
        y: by + k * (bh + gap),
        w: widest,
        h: bh,
      });
    }
    return {
      x: x,
      y: y,
      w: boxW,
      h: boxH,
      titleX: x + pad + Math.floor((innerW - titleW) / 2),
      titleY: y + pad,
      lineX: x + pad + Math.floor((innerW - lineW) / 2),
      lineY: y + pad + CHAR_H + 6,
      lineH: lineH,
      buttons: buttons,
    };
  }

  function drawDebugPanel(world, frame) {
    var d = frame.debug;
    if (!d) {
      return;
    }
    var pad = 3;
    var lineH = CHAR_H + 2;
    var seedLine = "SEED " + d.seed;
    var coordLine = "X:" + d.x + " Y:" + d.y;
    var innerW = Math.max(textWidth(seedLine), textWidth(coordLine));
    var boxW = innerW + pad * 2;
    var boxH = lineH * 2 + pad * 2;
    var x = 0;
    var y = 0;
    ctx.fillStyle = hudColors.menuBg;
    ctx.fillRect(x, y, boxW, boxH);
    ctx.fillStyle = hudColors.menuBorder;
    ctx.fillRect(x, y, boxW, 1);
    ctx.fillRect(x, y + boxH - 1, boxW, 1);
    ctx.fillRect(x, y, 1, boxH);
    ctx.fillRect(x + boxW - 1, y, 1, boxH);
    drawText(seedLine, x + pad, y + pad, hudColors.text);
    drawText(coordLine, x + pad, y + pad + lineH, hudColors.text);
  }

  function drawScreen(world, frame) {
    var s = frame.screen;
    var layout = screenLayout(world, frame);
    if (!s || !layout) {
      return;
    }
    if (s.kind === "result" || s.kind === "station") {
      ctx.fillStyle = "rgba(5, 6, 10, 0.72)";
      ctx.fillRect(0, 0, world.width, world.height);
    } else {
      ctx.fillStyle = "#05060a";
      ctx.fillRect(0, 0, world.width, world.height);
    }
    ctx.fillStyle = hudColors.menuBg;
    ctx.fillRect(layout.x, layout.y, layout.w, layout.h);
    ctx.fillStyle = hudColors.menuBorder;
    ctx.fillRect(layout.x, layout.y, layout.w, 1);
    ctx.fillRect(layout.x, layout.y + layout.h - 1, layout.w, 1);
    ctx.fillRect(layout.x, layout.y, 1, layout.h);
    ctx.fillRect(layout.x + layout.w - 1, layout.y, 1, layout.h);
    var titleColor =
      s.kind === "result"
        ? s.title === "GAME OVER"
          ? hudColors.statusLost
          : hudColors.statusWon
        : s.kind === "station"
          ? hudColors.statusWon
          : hudColors.menuBorder;
    drawText(s.title || "", layout.titleX, layout.titleY, titleColor);
    var lines = s.lines || [];
    for (var i = 0; i < lines.length; i++) {
      drawText(lines[i], layout.lineX, layout.lineY + i * layout.lineH, hudColors.text);
    }
    for (var k = 0; k < layout.buttons.length; k++) {
      drawButton(layout.buttons[k], buttonColors());
    }
  }

  function menuLayout(world, frame, layout) {
    if (!frame.menu) {
      return null;
    }
    var opts = frame.menu.options || [];
    var tall = frame.hudHeight >= 64;
    var pad = tall ? 4 : 3;
    var gap = tall ? 4 : 2;
    var bh = tall ? 24 : 12;
    var minW = tall ? 24 : 0;
    var widest = 0;
    for (var i = 0; i < opts.length; i++) {
      widest = Math.max(widest, textWidth(opts[i].label) + 6);
    }
    widest = Math.max(widest, minW);
    var boxW = widest + pad * 2;
    var boxH = opts.length * bh + Math.max(0, opts.length - 1) * gap + pad * 2;
    var tileSize = world.tileSize;
    var tileX = frame.menu.anchor.col * tileSize;
    var tileY = frame.menu.anchor.row * tileSize;
    var worldW = world.width;
    var worldH = layout.barY;
    var x = tileX + tileSize;
    if (x + boxW > worldW) {
      x = tileX - boxW;
    }
    x = Math.max(0, Math.min(worldW - boxW, x));
    var y = Math.max(0, Math.min(worldH - boxH, tileY));
    var buttons = [];
    for (var j = 0; j < opts.length; j++) {
      buttons.push({
        label: opts[j].label,
        enabled: opts[j].enabled,
        x: x + pad,
        y: y + pad + j * (bh + gap),
        w: widest,
        h: bh,
      });
    }
    return { x: x, y: y, w: boxW, h: boxH, buttons: buttons };
  }

  var app = Elm.Main.init();
  if (!document.body.contains(canvas)) {
    document.body.appendChild(canvas);
  }

  var needFrames = false;
  var rafId = null;
  function frameTick(ts) {
    rafId = null;
    app.ports.frame.send(ts);
    if (needFrames) {
      rafId = requestAnimationFrame(frameTick);
    }
  }

  function sendViewport() {
    app.ports.viewportSize.send({
      width: window.innerWidth,
      height: window.innerHeight,
    });
  }

  window.addEventListener("resize", sendViewport);
  sendViewport();

  var lastWorld = null;
  var lastFrame = null;
  var lastHud = null;
  var lastMenu = null;
  var lastScreen = null;

  var tileLayer = null;
  var tileLayerCtx = null;
  var layerKey = null;

  // Tile string codes (two chars per tile, row-major): kind/visibility code
  // 0 unseen, 1 empty, 2 debris, 3 fuel, 4 oxygen, 5 station; followed by
  // the rock variant digit (0-2).
  function renderTileLayer(world, frame) {
    var s = world.tileSize;
    var worldH = world.height - frame.hudHeight;
    var ox = -Math.round(world.camFracX * s);
    var oy = -Math.round(world.camFracY * s);
    var cols = Math.floor(world.width / s);
    var tiles = world.tiles || "";
    var layerCtx = tileLayerCtx;
    layerCtx.imageSmoothingEnabled = false;
    layerCtx.fillStyle = "#05060a";
    layerCtx.fillRect(0, 0, world.width, world.height);
    var mainCtx = ctx;
    ctx = layerCtx;
    for (var i = 0; i + 1 < tiles.length; i += 2) {
      var code = tiles[i];
      if (code === "0") {
        continue;
      }
      var index = i / 2;
      var col = index % cols;
      var row = Math.floor(index / cols);
      var x = col * s + ox;
      var y = row * s + oy;
      if (y + s > worldH) {
        continue;
      }
      var variant = (tiles.charCodeAt(i + 1) - 48) % 3;
      if (code === "2") {
        drawRock(x, y, variant);
      } else if (code === "4") {
        drawOxygen(x, y);
      } else if (code === "3") {
        drawFuel(x, y);
      } else if (code === "5") {
        drawStation(x, y);
      } else {
        ctx.fillStyle = palette.empty;
        ctx.fillRect(x, y, s - 1, s - 1);
      }
    }
    ctx = mainCtx;
  }

  function inside(rect, x, y) {
    return x >= rect.x && y >= rect.y && x < rect.x + rect.w && y < rect.y + rect.h;
  }

  function hitButton(buttons, x, y) {
    for (var i = 0; i < buttons.length; i++) {
      if (inside(buttons[i], x, y)) {
        return buttons[i];
      }
    }
    return null;
  }

  function pointerLogical(e) {
    if (!lastWorld) {
      return null;
    }
    var rect = canvas.getBoundingClientRect();
    var sx = rect.width / lastWorld.width;
    var sy = rect.height / lastWorld.height;
    if (sx === 0 || sy === 0) {
      return null;
    }
    return {
      x: Math.floor((e.clientX - rect.left) / sx),
      y: Math.floor((e.clientY - rect.top) / sy),
    };
  }

  function tileAtLogical(pos) {
    if (!lastWorld || !lastHud) {
      return null;
    }
    if (pos.y >= lastHud.barY) {
      return null;
    }
    var s = lastWorld.tileSize;
    var cols = Math.floor(lastWorld.width / s);
    var rows = Math.floor(lastHud.barY / s);
    var col = Math.floor(pos.x / s);
    var row = Math.floor(pos.y / s);
    if (col < 0 || row < 0 || col >= cols || row >= rows) {
      return null;
    }
    return { col: col, row: row };
  }

  canvas.addEventListener("pointermove", function (e) {
    if (e.pointerType !== "mouse") {
      return;
    }
    if (lastScreen || (lastFrame && lastFrame.dialogue)) {
      app.ports.tileHover.send(null);
      return;
    }
    var pos = pointerLogical(e);
    if (!pos) {
      app.ports.tileHover.send(null);
      return;
    }
    if (lastMenu && inside(lastMenu, pos.x, pos.y)) {
      app.ports.tileHover.send(null);
      return;
    }
    if (lastHud && pos.y >= lastHud.barY) {
      app.ports.tileHover.send(null);
      return;
    }
    app.ports.tileHover.send(tileAtLogical(pos));
  });

  canvas.addEventListener("pointerleave", function () {
    app.ports.tileHover.send(null);
  });

  canvas.addEventListener("click", function (e) {
    var pos = pointerLogical(e);
    if (!pos) {
      return;
    }
    if (!lastScreen && lastFrame && lastFrame.dialogue) {
      app.ports.dialogueTap.send("tap");
      app.ports.tileHover.send(null);
      return;
    }
    if (lastScreen) {
      var screenBtn = hitButton(lastScreen.buttons, pos.x, pos.y);
      if (screenBtn && screenBtn.enabled) {
        app.ports.screenAction.send(screenBtn.label);
      }
      app.ports.tileHover.send(null);
      return;
    }
    if (!lastHud) {
      return;
    }
    if (lastMenu && inside(lastMenu, pos.x, pos.y)) {
      var option = hitButton(lastMenu.buttons, pos.x, pos.y);
      if (option && option.enabled) {
        app.ports.menuAction.send(option.label);
      }
      app.ports.tileHover.send(null);
      return;
    }
    if (pos.y >= lastHud.barY) {
      var btn = hitButton(lastHud.buttons, pos.x, pos.y);
      if (btn && btn.enabled) {
        app.ports.hudAction.send(btn.label);
      }
      app.ports.tileHover.send(null);
      return;
    }
    var tile = tileAtLogical(pos);
    if (tile) {
      app.ports.tileTap.send(tile);
    }
  });

  app.ports.requestSeed.subscribe(function () {
    app.ports.seedReceived.send(Math.floor(Math.random() * 2147483647));
  });

  app.ports.draw.subscribe(function (view) {
    var world = view.world;
    var frame = view.frame;
    lastWorld = world;
    lastFrame = frame;
    needFrames = !!frame.animating;
    if (needFrames && rafId === null) {
      rafId = requestAnimationFrame(frameTick);
    }
    var cssW = world.width * frame.scale + "px";
    var cssH = world.height * frame.scale + "px";
    if (canvas.width !== world.width || canvas.height !== world.height) {
      canvas.width = world.width;
      canvas.height = world.height;
    }
    if (canvas.style.width !== cssW || canvas.style.height !== cssH) {
      canvas.style.width = cssW;
      canvas.style.height = cssH;
    }
    ctx.imageSmoothingEnabled = false;
    ctx.fillStyle = "#05060a";
    ctx.fillRect(0, 0, world.width, world.height);

    var screenKind = frame.screen ? frame.screen.kind : "";
    if (screenKind === "title" || screenKind === "help") {
      lastHud = null;
      lastMenu = null;
      lastScreen = screenLayout(world, frame);
      drawScreen(world, frame);
      return;
    }
    lastScreen = screenKind === "result" || screenKind === "station" ? screenLayout(world, frame) : null;

    var s = world.tileSize;
    var ox = -Math.round(world.camFracX * s);
    var oy = -Math.round(world.camFracY * s);

    var key = world.width + "x" + world.height + "|" + s + "|" + world.camFracX + "|" + world.camFracY + "|" + world.tiles;
    if (key !== layerKey) {
      if (!tileLayer || tileLayer.width !== world.width || tileLayer.height !== world.height) {
        tileLayer = document.createElement("canvas");
        tileLayer.width = world.width;
        tileLayer.height = world.height;
        tileLayerCtx = tileLayer.getContext("2d");
      }
      layerKey = key;
      renderTileLayer(world, frame);
    }
    ctx.drawImage(tileLayer, 0, 0);

    // overlays
    if (frame.interactive) {
      ctx.fillStyle = "#7fd8ff";
      frame.borders.forEach(function (b) {
        var x = b.col * s + ox;
        var y = b.row * s + oy;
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

      ctx.fillStyle = "rgba(200, 212, 232, 0.10)";
      frame.queuePath.forEach(function (p) {
        ctx.fillRect(p.col * s + ox, p.row * s + oy, s - 1, s - 1);
      });

      ctx.fillStyle = "rgba(127, 216, 255, 0.08)";
      frame.hoverPath.forEach(function (p) {
        ctx.fillRect(p.col * s + ox, p.row * s + oy, s - 1, s - 1);
      });

      frame.queuePath.forEach(function (p) {
        drawArrow(p.col * s + ox, p.row * s + oy, p.dir, "#f4f8ff");
      });

      frame.hoverPath.forEach(function (p) {
        drawArrow(p.col * s + ox, p.row * s + oy, p.dir, "rgba(127, 216, 255, 0.7)");
      });

      if (frame.target) {
        ctx.strokeStyle = "#f4f8ff";
        ctx.lineWidth = 2;
        ctx.strokeRect(
          frame.target.col * s + ox + 2,
          frame.target.row * s + oy + 2,
          s - 5,
          s - 5
        );
      }
    }

    // execution cues
    if (frame.cue) {
      drawCue(frame.cue, s);
    }

    // ship (camera-relative, fractional tile position)
    var sx = Math.floor(frame.shipX);
    var sy = Math.floor(frame.shipY);
    var heading = shipMasks[frame.shipHeading] ? frame.shipHeading : "N";
    if (frame.thrusting) {
      var flick = Math.floor(Date.now() / 80) % 2;
      drawMask(flameMasks[heading][flick], flameColors, sx, sy);
    }
    drawMask(shipMasks[heading], shipColors, sx, sy);

    // salvage pickup ghost above the ship
    if (frame.cue && frame.cue.kind === "salvage") {
      drawSalvageCue(frame.cue);
    }

    // HUD bar
    var layout = hudLayout(world, frame);
    lastHud = layout;
    ctx.fillStyle = hudColors.bg;
    ctx.fillRect(0, layout.barY, world.width, layout.hudH);
    ctx.fillStyle = hudColors.border;
    ctx.fillRect(0, layout.barY, world.width, 1);

    if (frame.dialogue) {
      lastMenu = null;
      drawDialogueBox(world, frame, layout);
      drawDebugPanel(world, frame);
      if (lastScreen) {
        drawScreen(world, frame);
      }
      return;
    }

    var topY = layout.topY;
    drawText("FUEL", layout.fuelLabelX, topY, hudColors.text);
    drawGauge(layout.fuelGaugeX, topY, frame.hud.fuel, frame.hud.fuelFlash ? flashColor(hudColors.fuelFill, frame.hud.flashProgress) : hudColors.fuelFill, layout.cells);
    drawText(String(frame.hud.fuel), layout.fuelValueX, topY, hudColors.text);

    drawText("O2", layout.o2LabelX, topY, hudColors.text);
    drawGauge(layout.o2GaugeX, topY, frame.hud.oxygen, frame.hud.oxygenFlash ? flashColor(hudColors.oxygenFill, frame.hud.flashProgress) : hudColors.oxygenFill, layout.cells);
    drawText(String(frame.hud.oxygen), layout.o2ValueX, topY, hudColors.text);

    drawText("SAL", layout.partsLabelX, topY, hudColors.text);
    drawText(String(frame.hud.parts), layout.partsValueX, topY, hudColors.text);

    drawText("TURN", layout.turnLabelX, topY, hudColors.text);
    drawText(String(frame.hud.turn), layout.turnValueX, topY, hudColors.text);

    for (var i = 0; i < layout.buttons.length; i++) {
      drawButton(layout.buttons[i], buttonColors());
    }

    drawText("Q", layout.slotLabelX, layout.slotY + 1, hudColors.text);
    for (var j = 0; j < frame.hud.maxActions; j++) {
      var slotX = layout.slotStart + j * (layout.slotW + layout.slotGap);
      var active = frame.hud.activeSlot === j;
      ctx.fillStyle = active ? "#2a4a6a" : hudColors.gaugeEmpty;
      ctx.fillRect(slotX, layout.slotY, layout.slotW, layout.slotH);
      ctx.fillStyle = active ? hudColors.menuBorder : hudColors.gaugeBorder;
      ctx.fillRect(slotX, layout.slotY, layout.slotW, 1);
      ctx.fillRect(slotX, layout.slotY + layout.slotH - 1, layout.slotW, 1);
      ctx.fillRect(slotX, layout.slotY, 1, layout.slotH);
      ctx.fillRect(slotX + layout.slotW - 1, layout.slotY, 1, layout.slotH);
      var label = frame.hud.queue[j];
      if (label) {
        var lw = textWidth(label);
        drawText(
          label,
          slotX + Math.floor((layout.slotW - lw) / 2),
          layout.slotY + 1,
          hudColors.text
        );
      }
    }

    if (frame.hud.status) {
      drawText(frame.hud.status, layout.statusX, layout.slotY + 1, hudColors.statusLost);
    }

    // Tile action menu
    var menu = menuLayout(world, frame, layout);
    lastMenu = menu;
    if (menu) {
      ctx.fillStyle = hudColors.menuBg;
      ctx.fillRect(menu.x, menu.y, menu.w, menu.h);
      ctx.fillStyle = hudColors.menuBorder;
      ctx.fillRect(menu.x, menu.y, menu.w, 1);
      ctx.fillRect(menu.x, menu.y + menu.h - 1, menu.w, 1);
      ctx.fillRect(menu.x, menu.y, 1, menu.h);
      ctx.fillRect(menu.x + menu.w - 1, menu.y, 1, menu.h);
      for (var k = 0; k < menu.buttons.length; k++) {
        drawButton(menu.buttons[k], menuColors());
      }
    }

    drawDebugPanel(world, frame);

    if (lastScreen) {
      drawScreen(world, frame);
    }
  });
})();
