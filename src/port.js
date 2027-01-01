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

  // 32x32 station sprite, drawn as four clipped 16x16 quadrants: 0 top-left,
  // 1 top-right, 2 bottom-left, 3 bottom-right.
  var stationMask = [
    "................................",
    ".........oooooooooooooo.........",
    "........ollllllllllllllo........",
    ".......ollllllllllllllmmo.......",
    "......ollllllllllllllmmmmo......",
    ".....ollloooooooooooooommmo.....",
    "....olllo......md......ommmo....",
    "...olllo.......md.......ommmo...",
    "..olllo........md........ommmo..",
    ".olllo.........md.........ommdo.",
    ".olllo.........md.........omddo.",
    ".olllo.........md.........odddo.",
    ".olllo......oooooooo......odddo.",
    ".olllo......ommmmmmo......odddo.",
    ".olllo......ommmmmmo......odddo.",
    ".olllommmmmmommmmmmommmmmmodddo.",
    ".ollloddddddommmmmmoddddddodddo.",
    ".olllo......ommmmmmo......odddo.",
    ".olllo......ommmmmmo......odddo.",
    ".olllo......oooooooo......odddo.",
    ".olllo.........md.........odddo.",
    ".ollmo.........md.........odddo.",
    ".olmmo.........md.........odddo.",
    "..ommmo........md........odddo..",
    "...ommmo.......md.......odddo...",
    "....ommmo......md......odddo....",
    ".....ommmoooooooooooooodddo.....",
    "......ommmmddddddddddddddo......",
    ".......ommddddddddddddddo.......",
    "........oddddddddddddddo........",
    ".........oooooooooooooo.........",
    "................................",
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

  // The enemy ship is the same mask with the reds and cyans swapped: cyan
  // hull, warm red cockpit, dark outline kept so it still reads on the grid.
  var enemyShipColors = {
    o: "#0e141f",
    l: "#9af0f4",
    m: "#3ec9d6",
    d: "#1f6f80",
    c: "#ff6a6a",
    r: "#fff0e8",
  };

  function drawSpawnerPad(x, y, s) {
    ctx.fillStyle = "#0d1622";
    ctx.fillRect(x, y, s - 1, s - 1);
    ctx.fillStyle = "#26364a";
    ctx.fillRect(x, y, s - 1, 1);
    ctx.fillRect(x, y, 1, s - 1);
    ctx.fillRect(x + s - 2, y, 1, s - 1);
    ctx.fillRect(x, y + s - 2, s - 1, 1);
    // Corner dots sit flush inside the outline, one pixel in at each corner.
    ctx.fillStyle = "#3ec9d6";
    ctx.fillRect(x + 1, y + 1, 2, 2);
    ctx.fillRect(x + s - 4, y + 1, 2, 2);
    ctx.fillRect(x + 1, y + s - 4, 2, 2);
    ctx.fillRect(x + s - 4, y + s - 4, 2, 2);
  }

  // Compact nose-up rocket for the minimap and the full map.
  var mapShipMaskN = [
    "...o...",
    "..olo..",
    "..oco..",
    "..omo..",
    ".olmlo.",
    "oolmloo",
    "oo...oo",
  ];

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
  var mapShipMasks = rotatedSet(mapShipMaskN);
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

  function drawIconMask(mask, x, y, cell, color) {
    ctx.fillStyle = color;
    for (var row = 0; row < mask.length; row++) {
      var line = mask[row];
      for (var col = 0; col < line.length; col++) {
        if (line[col] === "#") {
          ctx.fillRect(x + col * cell, y + row * cell, cell, cell);
        }
      }
    }
  }

  // Queued ability icons appear on their committed tile, starting three tiles
  // across, and shrink in place down to the 9 px tile icon.
  function drawIconFlights(world, frame, layout) {
    var flights = frame.iconFlights || [];
    if (flights.length === 0) {
      return;
    }
    var icons = { scan: scanIcon, ping: pingIcon, laser: laserIcon };
    var s = world.tileSize || 16;
    var startCell = Math.max(1, Math.floor((3 * s) / 9));
    for (var i = 0; i < flights.length; i++) {
      var f = flights[i];
      var mask = icons[f.kind];
      if (!mask) {
        continue;
      }
      var p = Math.max(0, Math.min(1, f.progress || 0));
      var cell = Math.max(1, Math.round(startCell + (1 - startCell) * p));
      var x = Math.round(f.x - 4.5 * cell);
      var y = Math.round(f.y - 4.5 * cell);
      drawIconMask(mask, x, y, cell, hudColors.text);
    }
  }

  function drawMask(mask, colors, x, y, scale) {
    var s = scale || 1;
    for (var row = 0; row < mask.length; row++) {
      var line = mask[row];
      for (var col = 0; col < line.length; col++) {
        var color = colors[line[col]];
        if (color) {
          ctx.fillStyle = color;
          ctx.fillRect(x + col * s, y + row * s, s, s);
        }
      }
    }
  }

  function rotKey(rot) {
    return ["E", "S", "W", "N"][((rot || 0) % 4 + 4) % 4];
  }

  function rotMask(mask, rot) {
    var m = mask;
    var n = ((rot || 0) % 4 + 4) % 4;
    for (var i = 0; i < n; i++) {
      m = rotateMask(m);
    }
    return m;
  }

  function drawRock(x, y, variant, rot) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    drawMask(rotMask(rockMasks[variant % rockMasks.length], rot), rockColors, x, y);
  }

  var oreColors = {
    o: "#1a2130",
    l: "#d8c46a",
    m: "#a48a3a",
    d: "#5c4a1c",
  };

  var oreSeamMask = [
    "................",
    "................",
    "................",
    "................",
    ".....ll.........",
    "....lmm.........",
    ".....lmm........",
    "......lmm.......",
    ".......lm.......",
    "........l.......",
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
  ];

  // Damaged mineable debris, keyed by remaining hits: 4 is a lightly chipped
  // shell, 1 a small remnant with rubble. Hand-drawn, never scaled copies.
  var damagedDebrisMasks = {
    1: [
      "................",
      "................",
      "................",
      ".....ooo........",
      "....ollmo.......",
      "....olmmdo......",
      "....ommddo......",
      ".....oddo.......",
      "......oo........",
      "................",
      "...oo...........",
      "..oddo..........",
      "...oo...........",
      "..........oo....",
      ".........oddo...",
      "..........oo....",
    ],
    2: [
      "................",
      "................",
      "....oooo........",
      "...ollmo........",
      "..olllmmo.......",
      "..olmmmdo.......",
      "..ommmddo.......",
      "...ommdo........",
      "....ooo.........",
      "................",
      "................",
      ".....oooddo.....",
      "....oddddddo....",
      ".....oooooo.....",
      "................",
      "................",
    ],
    3: [
      "................",
      "................",
      ".....oooo.......",
      "...oollmo.......",
      "..olllmmmmo.....",
      ".olllmmmmmdo....",
      ".olmmmmmmddo....",
      "..ommmmmdddo....",
      "...ommmddddo....",
      "...ommmdddo.....",
      "....omddddo.....",
      "....omdddo......",
      ".....oddo.......",
      "......oo........",
      "................",
      "................",
    ],
    4: [
      "................",
      "................",
      ".....oooo.......",
      "...oollmmoo.....",
      "..ollllmmmmo....",
      ".olllmmmmmmdo...",
      ".olmmmmmmmddo...",
      "..ommmmmmdddo...",
      "..ommmmmdddo....",
      "...ommmmdddo....",
      "...ommmddddoo...",
      "....omdddddo....",
      "....omddddo.....",
      ".....oddoo......",
      "......oo........",
      "................",
    ],
  };

  var damagedOreMasks = {
    1: [
      "................",
      "................",
      "................",
      "................",
      "................",
      ".....lm.........",
      ".....lm.........",
      "......lm........",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
    ],
    2: [
      "................",
      "................",
      "................",
      "................",
      "................",
      ".....lm.........",
      "....lmm.........",
      ".....lmm........",
      ".....lm.........",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
    ],
    3: [
      "................",
      "................",
      "................",
      "................",
      ".....ll.........",
      "....lmm.........",
      ".....lmm........",
      "......lmm.......",
      ".......lm.......",
      ".......l........",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
    ],
    4: [
      "................",
      "................",
      "................",
      "................",
      ".....ll.........",
      "....lmm.........",
      ".....lmm........",
      "......lmm.......",
      ".......lm.......",
      ".......l........",
      "................",
      "................",
      "................",
      "................",
      "................",
      "................",
    ],
  };

  // Mineable debris: rock with a gold mineral seam. state is the remaining
  // cycle count: 5 (or 0) is the intact sprite, 1-4 pick the hand-drawn damaged
  // mask for that many hits left.
  function drawMineableDebris(x, y, variant, state, rot) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    var st = state || 0;
    if (st >= 1 && st <= 4) {
      drawMask(rotMask(damagedDebrisMasks[st], rot), rockColors, x, y);
      drawMask(rotMask(damagedOreMasks[st], rot), oreColors, x, y);
      return;
    }
    drawMask(rotMask(rockMasks[variant % rockMasks.length], rot), rockColors, x, y);
    drawMask(rotMask(oreSeamMask, rot), oreColors, x, y);
  }

  var iceColors = {
    o: "#123040",
    l: "#d8f6ff",
    m: "#7fd8ff",
    d: "#2a7896",
  };

  var iceMask = [
    "................",
    ".......oo.......",
    "......ollo......",
    ".....olmo.......",
    "....olmmo....oo.",
    "...olmmdo...olo.",
    "...olmmdo..olmo.",
    "..olmmddo..omdo.",
    "..olmmddo..omdo.",
    "..ommdddo...oo..",
    "..ommdddo.......",
    "...omddddo......",
    "...omdddo.......",
    "....oddo........",
    ".....oo.........",
    "................",
  ];

  // Damaged ice, keyed by remaining hits: 4 lightly chipped, 1 a lone shard
  // with debris. Hand-drawn, never scaled copies.
  var damagedIceMasks = {
    1: [
      "................",
      "................",
      "................",
      "........oo......",
      ".......ollo.....",
      ".......omdo.....",
      "........oo......",
      "................",
      "................",
      "...oo...........",
      "..oddo..........",
      "...oo...........",
      "................",
      "..........o.....",
      ".........odo....",
      "..........o.....",
    ],
    2: [
      "................",
      "................",
      ".......oo.......",
      "......ollo......",
      ".....olmo.......",
      "....olmmo.......",
      "....omdo........",
      "....omdo........",
      ".....oo.........",
      "................",
      "................",
      "...oo...oo......",
      "..oddo.oddo.....",
      "...oo...oo......",
      "................",
      "................",
    ],
    3: [
      "................",
      ".......oo.......",
      "......ollo......",
      ".....olmo.......",
      "....olmmo.......",
      "...olmmdo.......",
      "...olmmdo.......",
      "...ommdo........",
      "...omddo........",
      "....odo.........",
      "....oo..........",
      ".......oo.......",
      "......odo.......",
      ".......oo.......",
      "................",
      "................",
    ],
    4: [
      "................",
      ".......oo.......",
      "......ollo......",
      ".....olmo.......",
      "....olmmo.......",
      "...olmmdo.......",
      "...olmmdo.......",
      "..olmmddo.......",
      "..olmmddo.......",
      "..ommdddo.......",
      "..ommdddo.......",
      "...omddddo......",
      "...omddddo......",
      "....oddo........",
      ".....oo.........",
      "................",
    ],
  };

  // Ice: cool crystalline cluster. state is the remaining cycle count: 5 (or 0)
  // is the intact sprite, 1-4 pick the hand-drawn damaged mask for that many
  // hits left.
  function drawIce(x, y, state, rot) {
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    var st = state || 0;
    if (st >= 1 && st <= 4) {
      drawMask(rotMask(damagedIceMasks[st], rot), iceColors, x, y);
      return;
    }
    drawMask(rotMask(iceMask, rot), iceColors, x, y);
  }

  function drawStation(x, y, quadrant) {
    var q = quadrant || 0;
    var qx = q % 2;
    var qy = Math.floor(q / 2);
    var w = qx === 0 ? 16 : 15;
    var h = qy === 0 ? 16 : 15;
    ctx.save();
    ctx.beginPath();
    ctx.rect(x, y, w, h);
    ctx.clip();
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, w, h);
    drawMask(stationMask, stationColors, x - qx * 16, y - qy * 16);
    ctx.restore();
  }

  // Same red/cyan family as the player's ship, so freighter pieces read as
  // parts of the player's own craft. b/a are engine flame colours.
  var freighterColors = {
    o: "#0e141f",
    l: "#ff9a8a",
    m: "#e0504a",
    d: "#9c2f33",
    c: "#7fd8ff",
    a: "#ffd27a",
    b: "#f08a24",
  };

  // 16x16 masks for the four freighter parts. Rounded blocks with cut
  // corners, shaded light top-left to dark bottom-right like the other
  // sprites. outerEdge paddings are trimmed at draw time when a neighbouring
  // tile is also a freighter part, so adjacent parts fuse into one hull.
  var freighterMasks = {
    0: [
      "................",
      "....oooooooo....",
      "...olllllllmo...",
      "..olccccccccdo..",
      ".ollccccccccddo.",
      ".ollccccccccddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollddddddddddo.",
      "..oldddddddddo..",
      "...oddddddddo...",
      "....oooooooo....",
      "................",
      "................",
    ],
    1: [
      "................",
      "....oooooooo....",
      "...olllllllmo...",
      "..ollllllllmdo..",
      ".olllllllllmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollddddddddddo.",
      "..oldddddddddo..",
      "...oddddddddo...",
      "....oooooooo....",
      "................",
      "................",
    ],
    2: [
      "................",
      "....oooooooo....",
      "...olllllllmo...",
      "..ollllllllmdo..",
      ".olllllllllmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollmmmmmmmmddo.",
      ".ollddddddddddo.",
      "..oobbo..oobbo..",
      "..obbao..oabbo..",
      "..obbo....obbo..",
      "...oo......oo...",
      "................",
      "................",
      "................",
    ],
    3: [
      "................",
      "....oooooooo....",
      "...olllllllmo...",
      "..ollllllllmdo..",
      ".olllllllllmddo.",
      ".ollddddddddddo.",
      ".olldlllllllddo.",
      ".olldlllllllddo.",
      ".ollddddddddddo.",
      ".olldlllllllddo.",
      ".olldlllllllddo.",
      ".ollddddddddddo.",
      "..oldddddddddo..",
      "...oddddddddo...",
      "....oooooooo....",
      "................",
    ],
  };

  // Connection ports at north rotation as a bitmask (N=1, E=2, S=4, W=8),
  // mirroring partPorts in src/Main.elm: Cockpit 14 (nose north closed),
  // Hull 15, Engine 11 (exhaust south closed), Cargo 15, indexed by kind
  // digit like freighterMasks.
  var freighterPorts = { 0: 14, 1: 15, 2: 11, 3: 15 };

  function rotatePortMask(mask, rot) {
    var m = mask & 15;
    var turns = ((rot || 0) % 4 + 4) % 4;
    for (var i = 0; i < turns; i++) {
      m = ((m << 1) & 15) | ((m >> 3) & 1);
    }
    return m;
  }

  function partValueMask(partValue) {
    var kind = partValue % 4;
    var rot = Math.floor(partValue / 4);
    var base = freighterPorts[kind];
    if (typeof base !== "number") {
      base = 15;
    }
    return rotatePortMask(base, rot);
  }

  // Screen side bits of the links object for a part at (col, row): a side is
  // linked only when this tile has that port and the orthogonal neighbour is
  // a freighter part whose rotated ports include the opposite side.
  var portOpposite = { 1: 4, 2: 8, 4: 1, 8: 2 };

  function freighterLinks(tiles, cols, rows, col, row, mask) {
    var side = function (dr, dc, bit) {
      if ((mask & bit) === 0) {
        return false;
      }
      var nr = row + dr;
      var nc = col + dc;
      if (nr < 0 || nc < 0 || nr >= rows || nc >= cols) {
        return false;
      }
      var ni = 2 * (nr * cols + nc);
      if (tiles.charAt(ni) !== "8") {
        return false;
      }
      var nv = parseInt(tiles.charAt(ni + 1), 16);
      if (isNaN(nv)) {
        nv = 0;
      }
      return (partValueMask(nv) & portOpposite[bit]) !== 0;
    };
    return {
      n: side(-1, 0, 1),
      e: side(0, 1, 2),
      s: side(1, 0, 4),
      w: side(0, -1, 8),
    };
  }

  // Draw one freighter part. links is { n, e, s, w } booleans telling which
  // screen sides are mutual port seams with a neighbouring freighter part.
  // A connected side clamps the sprite sample inward so the rim is stretched
  // past the seam and only the outer edges of the merged hull keep the
  // rounded rim. Interior seams on connected sides get a light top-left /
  // dark bottom-right bevel so a large hull reads as panelled plating
  // instead of one flat colour.
  // rot turns the mask clockwise in 90-degree steps (0 N, 1 E, 2 S, 3 W);
  // links stay screen-space because the rotated tile edge is still the edge.
  function drawFreighterPart(x, y, kindDigit, links, rot) {
    var mask = freighterMasks[kindDigit] || freighterMasks[1];
    var L = links || {};
    var turn = ((rot || 0) % 4 + 4) % 4;
    var rows = mask.length;
    var cols = mask[0].length;
    var B = 6; // rim band: 2 pad + 4 outline/highlight/shadow
    ctx.fillStyle = palette.debris;
    ctx.fillRect(x, y, 15, 15);
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        // Clamp the screen coordinate on connected sides first, then
        // inverse-rotate to the mask sample: a mutual port seam on screen
        // north/south pulls the sample row inward, west/east the sample
        // column, whatever the part's rotation.
        var rr = r;
        var cc = c;
        if (L.n && rr < B) {
          rr = B;
        } else if (L.s && rr >= rows - B) {
          rr = rows - 1 - B;
        }
        if (L.w && cc < B) {
          cc = B;
        } else if (L.e && cc >= cols - B) {
          cc = cols - 1 - B;
        }
        var sr = rr;
        var sc = cc;
        if (turn === 1) {
          sr = cols - 1 - cc;
          sc = rr;
        } else if (turn === 2) {
          sr = rows - 1 - rr;
          sc = cols - 1 - cc;
        } else if (turn === 3) {
          sr = cc;
          sc = rows - 1 - rr;
        }
        var ch = mask[sr][sc];
        // Panel bevel on connected edges: top/left seams catch the light,
        // bottom/right seams fall into shadow, so a large hull reads as
        // panelled plating instead of one flat colour.
        if (ch === "m" || ch === "l" || ch === "d") {
          if ((r === 0 && L.n) || (c === 0 && L.w)) {
            ch = "l";
          } else if ((r === rows - 1 && L.s) || (c === cols - 1 && L.e)) {
            ch = "d";
          }
        }
        // Keep the lighting on screen top-left / bottom-right: the mask
        // shades in its own frame, so a rotated highlight in the wrong half
        // flattens back to mid-tone.
        if ((r + c >= 15) && ch === "l") {
          ch = "m";
        } else if ((r + c < 15) && ch === "d") {
          ch = "m";
        }
        var color = freighterColors[ch];
        if (color) {
          ctx.fillStyle = color;
          ctx.fillRect(x + c, y + r, 1, 1);
        }
      }
    }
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
    panelBg: "#121826",
    accent: "#7fd8ff",
    slotBg: "#28344c",
    slotArmedBg: "#2a4a6a",
    slotBorder: "#5a6478",
    slotArmedBorder: "#7fd8ff",
    slotDisabledBg: "#1c2436",
    statusWon: "#7fffb0",
    statusLost: "#ff7f7f",
    tutorial: "#ffd27a",
  };

  var scanIcon = [
    "..#####..",
    ".#.....#.",
    "#...#...#",
    "#..###..#",
    "#..#.#..#",
    "#..###..#",
    "#...#...#",
    ".#.....#.",
    "..#####..",
  ];

  function drawScanIcon(x, y, color) {
    ctx.fillStyle = color;
    for (var row = 0; row < scanIcon.length; row++) {
      var line = scanIcon[row];
      for (var col = 0; col < line.length; col++) {
        if (line[col] === "#") {
          ctx.fillRect(x + col, y + row, 1, 1);
        }
      }
    }
  }

  // 9x9 signal dot with two arcs above it.
  var pingIcon = [
    "....#....",
    ".........",
    "..#####..",
    "...#.#...",
    "....#....",
    ".........",
    "..#...#..",
    "...#.#...",
    "....#....",
  ];

  function drawPingIcon(x, y, color) {
    ctx.fillStyle = color;
    for (var row = 0; row < pingIcon.length; row++) {
      var line = pingIcon[row];
      for (var col = 0; col < line.length; col++) {
        if (line[col] === "#") {
          ctx.fillRect(x + col, y + row, 1, 1);
        }
      }
    }
  }

  // 9x9 crossed-beam laser icon.
  var laserIcon = [
    "#.......#",
    ".#.....#.",
    "..#...#..",
    "...#.#...",
    "....#....",
    "...#.#...",
    "..#...#..",
    ".#.....#.",
    "#.......#",
  ];

  function drawLaserIcon(x, y, color) {
    ctx.fillStyle = color;
    for (var row = 0; row < laserIcon.length; row++) {
      var line = laserIcon[row];
      for (var col = 0; col < line.length; col++) {
        if (line[col] === "#") {
          ctx.fillRect(x + col, y + row, 1, 1);
        }
      }
    }
  }

  // 9x9 wrench icon for the build tab.
  var wrenchIcon = [
    "..##...#.",
    ".#..#..#.",
    ".#..#.#..",
    "..#..#...",
    "...#.#...",
    "....#....",
    "...#.#...",
    "..#...#..",
    ".#.....#.",
  ];

  function drawWrenchIcon(x, y, color) {
    ctx.fillStyle = color;
    for (var row = 0; row < wrenchIcon.length; row++) {
      var line = wrenchIcon[row];
      for (var col = 0; col < line.length; col++) {
        if (line[col] === "#") {
          ctx.fillRect(x + col, y + row, 1, 1);
        }
      }
    }
  }

  // 15x15 round rotate button: circular shaded shell like the Submit button
  // with a white clockwise round-arrow glyph in the middle.
  var rotateButtonMask = [
    ".....ooooo.....",
    "...ooHHHhhoo...",
    "..ooHHHhhhloo..",
    ".ooHWWWhhllloo.",
    ".oHWWWWhlllmdo.",
    "oHHHWWWlllWmddo",
    "oHHhWhlllmWmddo",
    "oHhhWlllmmWddso",
    "ohhhWlllmmWdsso",
    "ohhlWWmmmWWssko",
    ".ohllWWWWWdsko.",
    ".oolmmddddssko.",
    "..oommdddsskoo.",
    "...ooddsskoo...",
    ".....ooooo.....",
  ];

  var rotateButtonColors = {
    o: "#12263a",
    k: "#0b1a2a",
    s: "#144d73",
    d: "#1c6896",
    m: "#2d86b8",
    l: "#4fa8d8",
    h: "#8fd4f4",
    H: "#c4ecfc",
    W: "#ffffff",
  };

  function drawTab(tab) {
    var active = tab.active;
    var bg = active ? hudColors.bg : hudColors.panelBg;
    var border = active ? hudColors.accent : hudColors.gaugeBorder;
    var y = active ? tab.y : tab.y + 1;
    var h = tab.h - (active ? 0 : 1);
    ctx.fillStyle = bg;
    ctx.fillRect(tab.x, y, tab.w, h);
    ctx.fillStyle = border;
    ctx.fillRect(tab.x, y, tab.w, 1);
    ctx.fillRect(tab.x, y, 1, h);
    ctx.fillRect(tab.x + tab.w - 1, y, 1, h);
    if (!active) {
      ctx.fillRect(tab.x, y + h - 1, tab.w, 1);
    }
    var iconY = y + Math.floor((h - 9) / 2);
    var iconX = tab.x + Math.floor((tab.w - 9) / 2);
    if (tab.tab === "ship") {
      var shipW = mapShipMaskN[0].length;
      var shipH = mapShipMaskN.length;
      ctx.save();
      if (!active) {
        ctx.globalAlpha = 0.5;
      }
      drawMask(
        mapShipMaskN,
        shipColors,
        tab.x + Math.floor((tab.w - shipW) / 2),
        y + Math.floor((h - shipH) / 2)
      );
      ctx.restore();
    } else {
      var buildColor = active
        ? hudColors.text
        : tab.enabled
          ? hudColors.muted
          : hudColors.buttonDisabledText;
      drawWrenchIcon(iconX, iconY, buildColor);
    }
  }

  // 15x15 round red Submit button, pixel-art mask drawn at the button's scale.
  var submitMask = [
    "......ooo......",
    "...ooohhhooo...",
    "..oohhlllhmoo..",
    ".oohHHlllllmoo.",
    ".ohHHHlllllWmo.",
    ".ohHHmmmmmWWdk.",
    "ohmmmmmmmWWsmdk",
    "ohmWmmmmWWsmmdk",
    "ohmWWmmWWsmmmdk",
    ".ohsWWWWsmdddk.",
    ".omdsWWsdddddk.",
    ".oomdssdddddkk.",
    "..oomddddddkk..",
    "...ookdddkkk...",
    "......kkk......",
  ];

  var submitEnabledColors = {
    o: "#5a0d08",
    k: "#3a0704",
    h: "#ffc2b8",
    H: "#ffe4de",
    l: "#ff6b5a",
    m: "#e03024",
    d: "#a81810",
    s: "#8a140c",
    W: "#ffffff",
  };

  var submitDisabledColors = {
    o: "#2a0a08",
    k: "#200806",
    h: "#7a3a32",
    H: "#8a463e",
    l: "#6a201a",
    m: "#521814",
    d: "#3c100c",
    s: "#2e0c09",
    W: "#b08a84",
  };

  function drawSubmitButton(btn) {
    var n = submitMask.length;
    var scale = Math.max(1, Math.floor(Math.min(btn.w, btn.h) / n));
    var x = btn.x + Math.floor((btn.w - n * scale) / 2);
    var y = btn.y + Math.floor((btn.h - n * scale) / 2);
    drawMask(submitMask, btn.enabled ? submitEnabledColors : submitDisabledColors, x, y, scale);
  }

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
    "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
    ".": [".....", ".....", ".....", ".....", ".....", ".##..", ".##.."],
    ",": [".....", ".....", ".....", ".....", ".##..", ".##..", "..#.."],
    "!": ["..#..", "..#..", "..#..", "..#..", "..#..", ".....", "..#.."],
    "?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
    ":": [".....", ".##..", ".##..", ".....", ".##..", ".##..", "....."],
    "/": ["....#", "....#", "...#.", "..#..", ".#...", "#....", "#...."],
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
      drawPrompt(px, top + (rows.length - 1) * lineH + 2, hudColors.accent);
    }
  }

  function flashColor(base, progress) {
    // pulse between base and white over the flash duration
    var t = Math.sin(Math.PI * progress);
    return t > 0.5 ? "#f4f8ff" : base;
  }

  var cueGains = function (cue) {
    if (cue.gains && cue.gains.length) {
      return cue.gains;
    }
    if (cue.amount > 0) {
      return [{ resource: cue.resource, amount: cue.amount }];
    }
    return [];
  };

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
    } else if (cue.kind === "laser") {
      // laser spark on the targeted tile plus a floating gain per yielded resource
      var pulse = Math.sin(Math.PI * cue.progress);
      ctx.fillStyle = "rgba(255, 120, 90, " + (0.25 + 0.6 * pulse).toFixed(3) + ")";
      ctx.fillRect(cue.x + 4, cue.y + 4, s - 9, s - 9);
      ctx.fillStyle = "rgba(255, 220, 200, " + (0.5 * pulse).toFixed(3) + ")";
      ctx.fillRect(cue.x + 7, cue.y + 7, 2, 2);
      var gains = cueGains(cue);
      var riseAmt = Math.floor(cue.progress * 8);
      for (var gi = 0; gi < gains.length; gi++) {
        var gainEntry = gains[gi];
        var gain = "+" + gainEntry.amount;
        var gy = Math.floor(cue.y) - riseAmt;
        var gcolor = gainEntry.resource === "fuel" ? "#7fc48f" : gainEntry.resource === "oxygen" ? "#a6ecff" : "#c2ccda";
        var gx;
        if (gains.length > 1) {
          // stack multiple gains side by side so each stays centred on the tile
          var totalW = 0;
          for (var wi = 0; wi < gains.length; wi++) {
            totalW += textWidth("+" + gains[wi].amount) + 2;
          }
          totalW -= 2;
          var run = 0;
          for (var pi = 0; pi < gi; pi++) {
            run += textWidth("+" + gains[pi].amount) + 2;
          }
          gx = Math.floor(cue.x + (s - totalW) / 2 + run);
        } else {
          gx = Math.floor(cue.x + (s - textWidth(gain)) / 2);
        }
        ctx.globalAlpha = 1 - cue.progress;
        drawText(gain, gx, gy, gcolor);
        ctx.globalAlpha = 1;
      }
    } else if (cue.kind === "stall") {
      // rising NO FUEL label above the stalled ship
      var label = "NO FUEL";
      var rise = Math.floor(cue.progress * 8);
      var lx = Math.floor(cue.x + (s - textWidth(label)) / 2);
      var ly = Math.floor(cue.y) - rise;
      ctx.globalAlpha = 1 - cue.progress;
      drawText(label, lx, ly, hudColors.statusLost);
      ctx.globalAlpha = 1;
    }
  }

  var pingColors = {
    hot: "#ff3b30",
    warm: "#ffb020",
    cool: "#2fe0ff",
    cold: "#8a7dff",
  };

  var pingOrder = ["cold", "cool", "warm", "hot"];

  function pingHotter(reading) {
    var i = pingOrder.indexOf(reading);
    if (i < 0) {
      return pingColors.cold;
    }
    return pingColors[pingOrder[Math.min(pingOrder.length - 1, i + 1)]];
  }

  // Warm/cold ping: three expanding square flashes with a short gap between
  // them. Linear progress (not eased) so the three pulses are evenly spaced.
  // The reading arrives as "<step>:<side>", where side is the screen edge the
  // station lies toward ("left", "right", "top", "bottom"). All four edges
  // of the square flash the reading colour; the one edge on the station's side
  // flashes the next-hotter colour, thicker and brighter.
  function drawPingCue(cue, s) {
    var parts = String(cue.resource || "cold").split(":");
    var reading = parts[0];
    var side = parts[1] || "";
    var base = pingColors[reading] || pingColors.cold;
    var hot = pingHotter(reading);
    var p = Math.max(0, Math.min(1, cue.progress || 0));
    if (p >= 1) {
      return;
    }
    var within = (p * 3) % 1;
    if (within > 0.62) {
      return;
    }
    var t = within / 0.62;
    var alpha = 1 - 0.7 * t;
    var r = 2 + Math.floor(t * 26);
    var x0 = cue.x - r;
    var y0 = cue.y - r;
    var w = s + r * 2;
    ctx.globalAlpha = 0.35 * alpha;
    ctx.fillStyle = base;
    ctx.fillRect(cue.x, cue.y, s - 1, s - 1);
    ctx.lineWidth = 2;
    ctx.globalAlpha = alpha;
    ctx.strokeStyle = base;
    ctx.strokeRect(x0, y0, w, w);
    if (side) {
      var dx = side === "left" ? -1 : side === "right" ? 1 : 0;
      var dy = side === "top" ? -1 : side === "bottom" ? 1 : 0;
      ctx.strokeStyle = hot;
      ctx.lineWidth = 5;
      ctx.beginPath();
      if (dx !== 0) {
        var ex = dx < 0 ? x0 : x0 + w;
        ctx.moveTo(ex, y0);
        ctx.lineTo(ex, y0 + w);
      } else {
        var ey = dy < 0 ? y0 : y0 + w;
        ctx.moveTo(x0, ey);
        ctx.lineTo(x0 + w, ey);
      }
      ctx.stroke();
    }
    ctx.globalAlpha = 1;
    ctx.lineWidth = 1;
  }

  function drawButton(btn, colors) {
    ctx.fillStyle = btn.enabled ? colors.bg : colors.bgDisabled;
    ctx.fillRect(btn.x, btn.y, btn.w, btn.h);
    ctx.fillStyle = btn.enabled ? colors.border : colors.borderDisabled;
    ctx.fillRect(btn.x, btn.y, btn.w, 1);
    ctx.fillRect(btn.x, btn.y + btn.h - 1, btn.w, 1);
    ctx.fillRect(btn.x, btn.y, 1, btn.h);
    ctx.fillRect(btn.x + btn.w - 1, btn.y, 1, btn.h);
    var text = btn.text || btn.label;
    var tx = btn.x + Math.floor((btn.w - textWidth(text)) / 2);
    var ty = btn.y + Math.floor((btn.h - CHAR_H) / 2);
    drawText(text, tx, ty, btn.enabled ? colors.text : colors.textDisabled);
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

  function drawSlot(slot) {
    var bg = !slot.enabled ? hudColors.slotDisabledBg : slot.armed ? hudColors.slotArmedBg : hudColors.slotBg;
    var border = !slot.enabled
      ? hudColors.gaugeBorder
      : slot.armed
      ? hudColors.slotArmedBorder
      : hudColors.slotBorder;
    ctx.fillStyle = bg;
    ctx.fillRect(slot.x, slot.y, slot.w, slot.h);
    ctx.fillStyle = border;
    ctx.fillRect(slot.x, slot.y, slot.w, 1);
    ctx.fillRect(slot.x, slot.y + slot.h - 1, slot.w, 1);
    ctx.fillRect(slot.x, slot.y, 1, slot.h);
    ctx.fillRect(slot.x + slot.w - 1, slot.y, 1, slot.h);
    var textColor = slot.enabled ? hudColors.text : hudColors.buttonDisabledText;
    drawText(slot.label, slot.x + 2, slot.y + Math.floor((slot.h - CHAR_H) / 2), textColor);
    if (slot.ability === "scan") {
      drawScanIcon(slot.x + 10, slot.y + Math.floor((slot.h - 9) / 2), textColor);
    } else if (slot.ability === "ping") {
      drawPingIcon(slot.x + 10, slot.y + Math.floor((slot.h - 9) / 2), textColor);
    } else if (slot.ability === "laser") {
      drawLaserIcon(slot.x + 10, slot.y + Math.floor((slot.h - 9) / 2), textColor);
    }
  }

  // Icon-only round rotate control beside SUBMIT, active only in build mode.
  function drawRotateButton(button) {
    var n = rotateButtonMask.length;
    var scale = Math.max(1, Math.floor(Math.min(button.w, button.h) / n));
    var x = button.x + Math.floor((button.w - n * scale) / 2);
    var y = button.y + Math.floor((button.h - n * scale) / 2);
    drawMask(rotateButtonMask, rotateButtonColors, x, y, scale);
  }

  // Catalogue part button: key digit, the real world sprite at tile size
  // (already rotated to the build rotation) and the scrap price.
  function drawPartButton(part) {
    var bg = !part.enabled ? hudColors.slotDisabledBg : part.armed ? hudColors.slotArmedBg : hudColors.slotBg;
    var border = !part.enabled
      ? hudColors.gaugeBorder
      : part.armed
      ? hudColors.slotArmedBorder
      : hudColors.slotBorder;
    ctx.fillStyle = bg;
    ctx.fillRect(part.x, part.y, part.w, part.h);
    ctx.fillStyle = border;
    ctx.fillRect(part.x, part.y, part.w, 1);
    ctx.fillRect(part.x, part.y + part.h - 1, part.w, 1);
    ctx.fillRect(part.x, part.y, 1, part.h);
    ctx.fillRect(part.x + part.w - 1, part.y, 1, part.h);
    var textColor = part.enabled ? hudColors.text : hudColors.buttonDisabledText;
    drawText(part.key, part.x + 2, part.y + Math.floor((part.h - CHAR_H) / 2), textColor);
    var spriteX = part.x + 8;
    var spriteY = part.y + Math.floor((part.h - 16) / 2);
    ctx.save();
    if (!part.enabled) {
      ctx.globalAlpha = 0.45;
    }
    drawFreighterPart(spriteX, spriteY, partDigit(part.part), null, part.rot || 0);
    ctx.restore();
    var priceX = spriteX + 16 + 2;
    var priceY = part.y + Math.floor((part.h - CHAR_H) / 2);
    drawScrapMini(priceX, priceY - 2, !part.enabled);
    drawText(String(part.price), priceX + pillGlyphCols + 2, priceY, textColor);
  }

  // Terrain part sprite ids are 0..3 in the tile's hex second character.
  function partDigit(kind) {
    var digit = { cockpit: 0, hull: 1, engine: 2, cargo: 3 }[kind];
    return typeof digit === "number" ? digit : 1;
  }

  function drawGauge(x, y, value, maxValue, fillColor, cells) {
    var cellW = 4;
    var cellH = 6;
    var gap = 1;
    var max = maxValue > 0 ? maxValue : cells;
    var filled = value <= 0 ? 0 : Math.max(1, Math.ceil((cells * value) / max));
    filled = Math.max(0, Math.min(cells, filled));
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
    var pad = 4;
    var gap = 2;
    var cells = w.width < 240 ? 6 : 10;
    var gaugeW = cells * 5 - 1;
    var bh = tall ? 24 : 14;
    var rowGap = 2;

    // Top row: fuel gauge, oxygen gauge, scrap, turn counter (relative to block left).
    var ck = f.cockpit || { queue: true, submit: true, abilities: true, fuel: true, oxygen: true, stats: true };
    var topW = 0;
    var labelGap = w.width < 240 ? 3 : 4;
    var valueGap = w.width < 240 ? 4 : 8;
    var fuelLabel = 0;
    var fuelShown = ck.fuel;
    var oxygenShown = ck.oxygen;
    var statsShown = ck.stats;
    var fuelLabelW = fuelShown ? miniIcon + labelGap : 0;
    topW += fuelLabelW;
    var fuelGauge = topW;
    topW += fuelShown ? gaugeW + labelGap : 0;
    var fuelValue = topW;
    topW += fuelShown ? textWidth(String(f.hud.fuel)) + valueGap : 0;
    var o2Label = topW;
    topW += oxygenShown ? miniIcon + labelGap : 0;
    var o2Gauge = topW;
    topW += oxygenShown ? gaugeW + labelGap : 0;
    var o2Value = topW;
    topW += oxygenShown ? textWidth(String(f.hud.oxygen)) + valueGap : 0;
    var partsLabel = topW;
    topW += statsShown ? miniIcon + labelGap : 0;
    var partsValue = topW;
    topW += statsShown ? textWidth(String(f.hud.parts)) + valueGap : 0;
    var turnLabel = topW;
    topW += statsShown ? textWidth("TURN") + labelGap : 0;
    var turnValue = topW;
    topW += statsShown ? textWidth(String(f.hud.turn)) : 0;

    // Action bar: four ability slots and the big round red Submit button. Submit is a
    // round 2-row button on the right spanning the ability row and the queue row.
    // In build mode the ability row is replaced by the part catalogue row and the
    // queue row by the placed counter and Exit.
    var buildMode = !!f.hud.buildMode;
    var slotW = tall ? 24 : 20;
    var abilities = buildMode ? [] : ck.abilities ? f.hud.abilities || [] : [];
    var parts = buildMode ? f.hud.buildParts || [] : [];
    var queueH = tall ? 24 : 12;
    var partH = Math.max(bh, 18);
    var actionRows = 0;
    var rows = [[]];
    var rowW = 0;
    var items = [];
    var reserveSubmit = ck.submit ? slotW * 2 + gap : 0;
    var rotReserve = buildMode && ck.submit ? slotW * 2 + gap + gap : 0;
    reserveSubmit += rotReserve;
    var avail = Math.max(1, w.width - pad * 2 - reserveSubmit);
    for (var a = 0; a < abilities.length; a++) {
      var placed = {
        kind: "slot",
        label: abilities[a].key,
        ability: abilities[a].ability,
        armed: abilities[a].armed,
        enabled: abilities[a].enabled,
        row: rows.length - 1,
        x: 0,
        w: slotW,
        h: bh,
      };
      if (rows[rows.length - 1].length > 0 && rowW + gap + slotW > avail) {
        rows.push([]);
        rowW = 0;
        placed.row = rows.length - 1;
      }
      if (rows[rows.length - 1].length > 0) {
        rowW += gap;
      }
      placed.x = rowW;
      items.push(placed);
      rows[rows.length - 1].push(placed);
      rowW += slotW;
    }
    for (var pa = 0; pa < parts.length; pa++) {
      var partW = 8 + 16 + 2 + pillGlyphCols + 2 + textWidth(String(parts[pa].price)) + 3;
      var partItem = {
        kind: "part",
        label: "part:" + parts[pa].kind,
        part: parts[pa].kind,
        key: parts[pa].key,
        price: parts[pa].price,
        rot: parts[pa].rot || 0,
        armed: parts[pa].armed,
        enabled: parts[pa].enabled,
        row: rows.length - 1,
        x: 0,
        w: partW,
        h: partH,
      };
      if (rows[rows.length - 1].length > 0 && rowW + gap + partW > avail) {
        rows.push([]);
        rowW = 0;
        partItem.row = rows.length - 1;
      }
      if (rows[rows.length - 1].length > 0) {
        rowW += gap;
      }
      partItem.x = rowW;
      items.push(partItem);
      rows[rows.length - 1].push(partItem);
      rowW += partW;
    }
    var actionW = 0;
    var rowHeights = [];
    for (var r = 0; r < rows.length; r++) {
      if (rows[r].length === 0) {
        continue;
      }
      actionRows = r + 1;
      actionW = Math.max(actionW, rows[r][rows[r].length - 1].x + rows[r][rows[r].length - 1].w);
      var rowH = 0;
      for (var ri = 0; ri < rows[r].length; ri++) {
        rowH = Math.max(rowH, rows[r][ri].h);
      }
      rowHeights[r] = rowH;
    }
    var rowOffsets = [];
    var rowCursor = 0;
    for (var rr = 0; rr < actionRows; rr++) {
      rowOffsets[rr] = rowCursor;
      rowCursor += (rowHeights[rr] || bh) + rowGap;
    }
    var actionRowH = Math.max(0, rowCursor - rowGap);
    var submitH = Math.max(bh * 2 + rowGap, actionRowH + (tall ? 2 : 3) + queueH);
    var submitW = submitH;

    // Queue row: Q, queue slots, Undo button, status text (relative to block left).
    // In build mode: placed counter instead.
    var slotStart = textWidth("Q") + 4;
    var qSlotW = tall ? 14 : 12;
    var qSlotH = tall ? 12 : 10;
    var qSlotGap = 2;
    var slotsW = !buildMode && ck.queue ? slotStart + f.hud.maxActions * (qSlotW + qSlotGap) - qSlotGap : 0;
    var undoW = Math.max(tall ? 40 : 30, textWidth("UNDO") + 6);
    var placedLabel = "PLACED " + (f.hud.placed || 0) + "/" + (f.hud.maxActions || 0);
    var undoX = slotsW + 4;
    var statusX = buildMode ? textWidth(placedLabel) + 8 : undoX + undoW + 8;
    var statusW = textWidth(f.hud.status || "");
    var slotsRowW = statusW > 0
      ? statusX + statusW
      : buildMode
        ? textWidth(placedLabel)
        : ck.queue
          ? undoX + undoW
          : 0;

    var actionTotalW = ck.submit ? Math.max(actionW, slotsRowW) + gap + submitW + rotReserve : Math.max(actionW, slotsRowW);
    var blockW = Math.max(topW, actionTotalW, 1);
    var left = Math.max(pad, Math.floor((w.width - blockW) / 2));
    var topY = barY + (tall ? 2 : 4);
    var actionY = topY + 9;

    for (var b = 0; b < items.length; b++) {
      items[b].x += left;
      items[b].y = actionY + (rowOffsets[items[b].row] || 0);
    }

    var queueY = actionY + (actionRows > 0 ? actionRowH + (tall ? 2 : 3) : 0);
    if (ck.submit) {
      // Submit spans the action and queue rows on the right, so the queue row
      // never rises above its lower edge (and never clips the round button).
      queueY = actionY + Math.max(queueY - actionY, submitH - queueH);
    }
    var submitButton = ck.submit
      ? {
          kind: "submit",
          label: "Submit",
          enabled: f.hud.submitEnabled,
          x: left + Math.max(actionW, slotsRowW) + gap + rotReserve,
          y: actionY,
          w: submitW,
          h: submitH,
        }
      : null;
    var rotateButton = buildMode && ck.submit
      ? {
          kind: "rotate",
          label: "rotate",
          enabled: true,
          x: left + Math.max(actionW, slotsRowW) + gap,
          y: actionY,
          w: submitW,
          h: submitH,
        }
      : null;
    var undoButton = {
      kind: "undo",
      label: "Undo",
      enabled: f.hud.undoEnabled,
      x: left + undoX,
      y: queueY,
      w: undoW,
      h: queueH,
    };

    // Cockpit tabs: two icon-only tabs attached to the HUD top edge, centred
    // on the canvas so they never shift with the HUD content width. The active
    // tab merges into the bar (no bottom border); the inactive one sits 1 px
    // lower.
    var tabsShown = !!ck.tabs;
    var tabW = tall ? 22 : 18;
    var tabH = tall ? 16 : 14;
    var tabGap = 1;
    var tabY = barY - tabH + 1;
    var tabX = Math.floor((w.width - (tabW * 2 + tabGap)) / 2);
    var tabButtons = [];
    if (tabsShown) {
      var shipTab = {
        kind: "tab",
        tab: "ship",
        label: "tab:ship",
        active: !buildMode,
        enabled: true,
        x: tabX,
        y: tabY,
        w: tabW,
        h: tabH,
      };
      var buildTab = {
        kind: "tab",
        tab: "build",
        label: "tab:build",
        active: buildMode,
        enabled: !!ck.buildTabEnabled,
        x: tabX + tabW + tabGap,
        y: tabY,
        w: tabW,
        h: tabH,
      };
      tabButtons.push(shipTab);
      tabButtons.push(buildTab);
    }

    var buttons = [];
    for (var k = 0; k < items.length; k++) {
      buttons.push(items[k]);
    }
    if (submitButton) {
      buttons.push(submitButton);
    }
    if (rotateButton) {
      buttons.push(rotateButton);
    }
    if (!buildMode && ck.queue) {
      buttons.push(undoButton);
    }
    for (var tb = 0; tb < tabButtons.length; tb++) {
      buttons.push(tabButtons[tb]);
    }

    return {
      barY: barY,
      hudH: hudH,
      left: left,
      blockW: blockW,
      blockY: topY - 3,
      blockH: queueY + queueH - topY + 6,
      buttons: buttons,
      tabs: tabButtons,
      topY: topY,
      cells: cells,
      fuelShown: fuelShown,
      oxygenShown: oxygenShown,
      statsShown: statsShown,
      queueShown: ck.queue && !buildMode,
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
      slotW: qSlotW,
      slotH: qSlotH,
      slotGap: qSlotGap,
      slotY: queueY + Math.floor((queueH - qSlotH) / 2),
      statusX: left + statusX,
      statusY: queueY + Math.floor((queueH - CHAR_H) / 2),
      buildMode: buildMode,
      placedX: left,
      placedY: queueY + Math.floor((queueH - CHAR_H) / 2),
      placedText: placedLabel,
    };
  }

  function screenLayout(world, frame) {
    var s = frame.screen;
    if (!s) {
      return null;
    }
    if (s.kind === "station" && s.layout) {
      var l = s.layout;
      return {
        kind: "station",
        layout: l,
        x: l.box.x,
        y: l.box.y,
        w: l.box.w,
        h: l.box.h,
        buttons: l.buttons || [],
      };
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
    var legend = s.kind === "help";
    var legendEntries = [
      ["fuel", "FUEL"],
      ["oxygen", "OXYGEN"],
      ["scrap", "SCRAP"],
    ];
    var legendGap = 8;
    var legendW = 0;
    for (var lg = 0; lg < legendEntries.length; lg++) {
      legendW += miniIcon + 2 + textWidth(legendEntries[lg][1]) + (lg > 0 ? legendGap : 0);
    }
    var legendH = legend ? miniIcon + 6 : 0;
    var innerW = Math.max(titleW, lineW, widest, legend ? legendW : 0);
    var contentH = CHAR_H + 6 + legendH + lines.length * lineH;
    if (opts.length > 0) {
      contentH += gap + opts.length * (bh + gap);
    }
    var boxW = innerW + pad * 2;
    var boxH = contentH + pad * 2;
    var x = Math.max(0, Math.floor((world.width - boxW) / 2));
    var y = Math.max(0, Math.floor((world.height - boxH) / 2));
    var buttons = [];
    var legendY = y + pad + CHAR_H + 6;
    var lineY = legendY + legendH;
    var by = lineY + lines.length * lineH;
    if (opts.length > 0) {
      by += gap;
    }
    for (var k = 0; k < opts.length; k++) {
      buttons.push({
        id: opts[k].id || opts[k].label,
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
      legendX: x + pad + Math.floor((innerW - legendW) / 2),
      legendY: legendY,
      legend: legend ? legendEntries : null,
      lineX: x + pad + Math.floor((innerW - lineW) / 2),
      lineY: lineY,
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
    ctx.fillStyle = hudColors.panelBg;
    ctx.fillRect(x, y, boxW, boxH);
    ctx.fillStyle = hudColors.accent;
    ctx.fillRect(x, y, boxW, 1);
    ctx.fillRect(x, y + boxH - 1, boxW, 1);
    ctx.fillRect(x, y, 1, boxH);
    ctx.fillRect(x + boxW - 1, y, 1, boxH);
    drawText(seedLine, x + pad, y + pad, hudColors.text);
    drawText(coordLine, x + pad, y + pad + lineH, hudColors.text);
  }

  // Scrap pile for a mined part yield. Scrap is dull metal, not gold.
  var scrapColors = {
    o: "#1a2130",
    l: "#c2ccda",
    m: "#8d99ab",
    d: "#566173",
  };

  var scrapMask = [
    "................",
    "................",
    "......oooo......",
    ".....olllmo.....",
    "....olllmmmo....",
    "...ollmmmmddo...",
    "..ollmmmmdddo...",
    "..ollmmmddddo...",
    "...olmmmddddo...",
    "....ommmdddo....",
    ".....ommdddo....",
    "......ooddo.....",
    ".......ooo......",
    "................",
    "................",
    "................",
  ];

  // 9x9 HUD resource icons, matching the world sprites in shape and colour.
  // Fuel is the canister body, oxygen the bubble cluster, scrap the pile.
  var miniIcon = 9;

  var fuelMiniMask = [
    "...oooo...",
    "...olmo...",
    "..oooooo..",
    ".olllmmdo.",
    ".oddddddo.",
    ".olllmmdo.",
    ".olllmmdo.",
    ".olllmmdo.",
    ".oooooooo.",
  ];

  var oxygenMiniMask = [
    "...ooo....",
    "..ollmo...",
    "..olmmo.oo",
    "..omdo.olo",
    "...oo..omo",
    ".ooo...oo.",
    "ollmo.....",
    "olmmo.....",
    ".ooo......",
  ];

  var scrapMiniMask = [
    ".........",
    "..oooo...",
    ".olllmo..",
    "olllmmmo.",
    "ollmmmmdo",
    ".olmmmdo.",
    "..ommdo..",
    "...odo...",
    ".........",
  ];

  var miniMasks = {
    fuel: { mask: fuelMiniMask, colors: fuelColors },
    oxygen: { mask: oxygenMiniMask, colors: oxygenColors },
    scrap: { mask: scrapMiniMask, colors: scrapColors },
  };

  function drawResourceMini(resource, x, y, dim) {
    var sprite = miniMasks[resource] || miniMasks.scrap;
    ctx.save();
    if (dim) {
      ctx.globalAlpha = 0.45;
    }
    drawMask(sprite.mask, sprite.colors, x, y);
    ctx.restore();
  }

  function logText(entry) {
    return "+" + entry.amount;
  }

  function logColor(entry) {
    if (entry.resource === "fuel") {
      return "#7fc48f";
    }
    if (entry.resource === "oxygen") {
      return "#a6ecff";
    }
    return "#c2ccda";
  }

  function logMask(entry) {
    if (entry.resource === "fuel") {
      return { mask: fuelMask, colors: fuelColors };
    }
    if (entry.resource === "oxygen") {
      return { mask: oxygenMask, colors: oxygenColors };
    }
    return { mask: scrapMask, colors: scrapColors };
  }

  function logIcon(entry) {
    if (entry.resource === "fuel") {
      return "fuel";
    }
    if (entry.resource === "oxygen") {
      return "oxygen";
    }
    return "scrap";
  }

  // Shared log panel geometry: bottom-left of the world area, just above the HUD bar.
  function logLayout(world, frame) {
    var entries = frame.log || [];
    var pad = 3;
    var lineH = CHAR_H + 3;
    var boxW = miniIcon + 2 + textWidth("+8") + pad * 2;
    var maxH = 5 * lineH - 3 + pad * 2;
    var boxH = entries.length > 0 ? entries.length * lineH - 3 + pad * 2 : maxH;
    return { x: 2, y: world.height - frame.hudHeight - boxH - 2, w: boxW, h: boxH, pad: pad, lineH: lineH };
  }

  function drawPickupLog(world, frame) {
    var entries = frame.log || [];
    if (entries.length === 0) {
      return;
    }
    var l = logLayout(world, frame);
    ctx.fillStyle = hudColors.panelBg;
    ctx.fillRect(l.x, l.y, l.w, l.h);
    ctx.fillStyle = hudColors.accent;
    ctx.fillRect(l.x, l.y, l.w, 1);
    ctx.fillRect(l.x, l.y + l.h - 1, l.w, 1);
    ctx.fillRect(l.x, l.y, 1, l.h);
    ctx.fillRect(l.x + l.w - 1, l.y, 1, l.h);
    for (var j = 0; j < entries.length; j++) {
      var entry = entries[j];
      ctx.globalAlpha = Math.max(0, Math.min(1, entry.alpha));
      var rowY = l.y + l.pad + j * l.lineH;
      drawResourceMini(logIcon(entry), l.x + l.pad, rowY - Math.floor((miniIcon - CHAR_H) / 2), false);
      drawText(logText(entry), l.x + l.pad + miniIcon + 2, rowY, logColor(entry));
    }
    ctx.globalAlpha = 1;
  }

  // Mined yields dash from their tile to the log panel border before the
  // entry appears in the log. Quadratic curve with an upward control point.
  function drawLogFlights(world, frame) {
    var flights = frame.logFlights || [];
    if (flights.length === 0) {
      return;
    }
    var l = logLayout(world, frame);
    var targetX = l.x + l.w;
    var targetY = world.height - frame.hudHeight - 4;
    for (var i = 0; i < flights.length; i++) {
      var f = flights[i];
      var t = Math.max(0, Math.min(1, f.progress));
      var cx = (f.x + targetX) / 2;
      var cy = Math.min(f.y, targetY) - 18;
      var u = 1 - t;
      var px = Math.floor(u * u * f.x + 2 * u * t * cx + t * t * targetX);
      var py = Math.floor(u * u * f.y + 2 * u * t * cy + t * t * targetY);
      var sprite = logMask(f);
      var mask = sprite.mask;
      var maskW = mask[0].length;
      var maskH = mask.length;
      ctx.globalAlpha = t > 0.85 ? (1 - t) / 0.15 : 1;
      drawMask(mask, sprite.colors, px - Math.floor(maskW / 2), py - Math.floor(maskH / 2));
    }
    ctx.globalAlpha = 1;
  }

  function drawMinimapTile(code, x, y, size) {
    if (code === "0") {
      return;
    }
    if (code === "2") {
      ctx.fillStyle = rockColors.m;
    } else if (code === "6") {
      ctx.fillStyle = oreColors.m;
    } else if (code === "7") {
      ctx.fillStyle = iceColors.m;
    } else if (code === "5") {
      ctx.fillStyle = stationColors.m;
    } else if (code === "8") {
      ctx.fillStyle = freighterColors.m;
    } else {
      ctx.fillStyle = palette.empty;
    }
    ctx.fillRect(x, y, size, size);
  }

  function drawMapShip(cellX, cellY, cell, heading) {
    var mask = mapShipMasks[heading] || mapShipMasks.N;
    var w = mask[0].length;
    var h = mask.length;
    drawMask(
      mask,
      shipColors,
      cellX + Math.floor(cell / 2) - Math.floor(w / 2),
      cellY + Math.floor(cell / 2) - Math.floor(h / 2)
    );
  }

  function drawMinimap(world, frame) {
    var m = frame.minimap;
    if (!m) {
      return;
    }
    ctx.fillStyle = hudColors.panelBg;
    ctx.fillRect(m.x, m.y, m.w, m.h);
    ctx.fillStyle = hudColors.accent;
    ctx.fillRect(m.x, m.y, m.w, 1);
    ctx.fillRect(m.x, m.y + m.h - 1, m.w, 1);
    ctx.fillRect(m.x, m.y, 1, m.h);
    ctx.fillRect(m.x + m.w - 1, m.y, 1, m.h);
    var gx = m.x + 1;
    var gy = m.y + 1;
    var cell = m.cell || 1;
    var tiles = m.tiles || "";
    for (var i = 0; i + 1 < tiles.length; i += 2) {
      var index = i / 2;
      var col = index % m.cols;
      var row = Math.floor(index / m.cols);
      drawMinimapTile(tiles[i], gx + col * cell, gy + row * cell, cell);
    }
    ctx.strokeStyle = "rgba(244, 248, 255, 0.6)";
    ctx.lineWidth = 1;
    var vx0 = Math.max(0, m.viewCol);
    var vy0 = Math.max(0, m.viewRow);
    var vx1 = Math.min(m.cols, m.viewCol + m.viewCols);
    var vy1 = Math.min(m.rows, m.viewRow + m.viewRows);
    if (vx1 > vx0 && vy1 > vy0) {
      ctx.strokeRect(
        gx + vx0 * cell + 0.5,
        gy + vy0 * cell + 0.5,
        Math.max(1, (vx1 - vx0) * cell - 1),
        Math.max(1, (vy1 - vy0) * cell - 1)
      );
    }
    ctx.save();
    ctx.beginPath();
    ctx.rect(gx, gy, m.cols * cell, m.rows * cell);
    ctx.clip();
    drawMapShip(gx + m.shipCol * cell, gy + m.shipRow * cell, cell, m.shipHeading);
    ctx.restore();
  }

  function drawMapOverlay(world, frame) {
    var m = frame.map;
    if (!m) {
      return;
    }
    ctx.fillStyle = "rgba(5, 6, 10, 0.72)";
    ctx.fillRect(0, 0, world.width, world.height);
    ctx.fillStyle = hudColors.panelBg;
    ctx.fillRect(m.x, m.y, m.w, m.h);
    ctx.fillStyle = hudColors.accent;
    ctx.fillRect(m.x, m.y, m.w, 1);
    ctx.fillRect(m.x, m.y + m.h - 1, m.w, 1);
    ctx.fillRect(m.x, m.y, 1, m.h);
    ctx.fillRect(m.x + m.w - 1, m.y, 1, m.h);
    drawText("MAP", m.titleX, m.titleY, hudColors.accent);
    var cell = m.cell || 1;
    var tiles = m.tiles || "";
    for (var i = 0; i + 1 < tiles.length; i += 2) {
      var index = i / 2;
      var col = index % m.cols;
      var row = Math.floor(index / m.cols);
      drawMinimapTile(tiles[i], m.gridX + col * cell, m.gridY + row * cell, cell);
    }
    ctx.save();
    ctx.beginPath();
    ctx.rect(m.gridX, m.gridY, m.cols * cell, m.rows * cell);
    ctx.clip();
    drawMapShip(m.gridX + m.shipCol * cell, m.gridY + m.shipRow * cell, cell, m.shipHeading);
    ctx.restore();
    drawButton(m.close, buttonColors());
  }

  // Price pill: cropped scrap glyph (rows 2-12, cols 2-13 of scrapMask) plus
  // the price text, or MAX. Disabled pills draw dimmed.
  var pillGlyphRows = 11;
  var pillGlyphCols = 11;

  function drawScrapMini(x, y, dim) {
    ctx.save();
    ctx.beginPath();
    ctx.rect(x, y, pillGlyphCols, pillGlyphRows);
    ctx.clip();
    if (dim) {
      ctx.globalAlpha = 0.45;
    }
    drawMask(scrapMask, scrapColors, x - 2, y - 2);
    ctx.restore();
  }

  function drawPill(pill, bg) {
    var colors = bg || buttonColors();
    ctx.fillStyle = pill.enabled ? colors.bg : colors.bgDisabled;
    ctx.fillRect(pill.x, pill.y, pill.w, pill.h);
    ctx.fillStyle = pill.enabled ? colors.border : colors.borderDisabled;
    ctx.fillRect(pill.x, pill.y, pill.w, 1);
    ctx.fillRect(pill.x, pill.y + pill.h - 1, pill.w, 1);
    ctx.fillRect(pill.x, pill.y, 1, pill.h);
    ctx.fillRect(pill.x + pill.w - 1, pill.y, 1, pill.h);
    var hasPrice = pill.price !== null && pill.price !== undefined;
    var label = hasPrice ? String(pill.price) : "MAX";
    var glyphW = hasPrice ? pillGlyphCols + 2 : 0;
    var labelW = textWidth(label);
    var tx = pill.x + Math.floor((pill.w - (glyphW + labelW)) / 2);
    var ty = pill.y + Math.floor((pill.h - CHAR_H) / 2);
    if (hasPrice) {
      drawScrapMini(tx, ty - Math.floor((pillGlyphRows - CHAR_H) / 2), !pill.enabled);
    }
    drawText(label, tx + glyphW, ty, pill.enabled ? colors.text : colors.textDisabled);
  }

  function drawStationScreen(s, l, titleColor, frame) {
    var hud = (frame && frame.hud) || {};
    drawText(s.title || "", l.title.x, l.title.y, titleColor);
    if (l.wallet) {
      var countText = String(l.wallet.count);
      drawScrapMini(l.wallet.x, l.wallet.y - 2, false);
      drawText(countText, l.wallet.x + pillGlyphCols + 3, l.wallet.y, hudColors.text);
    }
    var seps = l.separators || [];
    for (var sp = 0; sp < seps.length; sp++) {
      ctx.fillStyle = hudColors.gaugeBorder;
      ctx.fillRect(seps[sp].x, seps[sp].y, seps[sp].w, seps[sp].h);
    }
    var rows = l.rows || [];
    for (var ri = 0; ri < rows.length; ri++) {
      var r = rows[ri];
      if (r.kind === "fuel" || r.kind === "oxygen") {
        if (r.sprite) {
          if (r.kind === "fuel") {
            drawMask(fuelMask, fuelColors, r.sprite.x, r.sprite.y);
          } else {
            drawMask(oxygenMask, oxygenColors, r.sprite.x, r.sprite.y);
          }
        }
        if (r.gauge) {
          drawGauge(
            r.gauge.x,
            r.gauge.y,
            r.kind === "fuel" ? hud.fuel : hud.oxygen,
            r.kind === "fuel" ? hud.maxFuel : hud.maxOxygen,
            r.kind === "fuel" ? hudColors.fuelFill : hudColors.oxygenFill,
            r.gauge.cells
          );
        }
      } else if (r.kind === "slots") {
        if (r.sprite) {
          var qw = textWidth("Q");
          var qx = r.sprite.x + Math.floor((r.sprite.w - qw) / 2);
          var qy = r.sprite.y + Math.floor((r.sprite.h - CHAR_H) / 2);
          drawText("Q", qx, qy, hudColors.text);
        }
        if (r.gauge) {
          var cellW = 12;
          var cellH = 10;
          var gap = 2;
          var unlocked = 4;
          for (var ci = 0; ci < r.gauge.cells; ci++) {
            var cx = r.gauge.x + ci * (cellW + gap);
            var cy = r.gauge.y;
            var extra = ci >= unlocked;
            ctx.fillStyle = extra ? hudColors.slotArmedBg : hudColors.gaugeEmpty;
            ctx.fillRect(cx, cy, cellW, cellH);
            ctx.fillStyle = extra ? hudColors.accent : hudColors.gaugeBorder;
            ctx.fillRect(cx, cy, cellW, 1);
            ctx.fillRect(cx, cy + cellH - 1, cellW, 1);
            ctx.fillRect(cx, cy, 1, cellH);
            ctx.fillRect(cx + cellW - 1, cy, 1, cellH);
          }
        }
      } else if ((r.kind === "scan" || r.kind === "laser") && r.sprite) {
        var sx = r.sprite.x + Math.floor((r.sprite.w - 9) / 2);
        var sy = r.sprite.y + Math.floor((r.sprite.h - 9) / 2);
        if (r.kind === "laser") {
          drawLaserIcon(sx, sy, hudColors.text);
        } else {
          drawScanIcon(sx, sy, hudColors.text);
        }
      }
      if (r.amount) {
        drawText(r.amount.text, r.amount.x, r.amount.y, hudColors.muted);
      }
      drawText(r.level.text, r.level.x, r.level.y, hudColors.accent);
      drawPill(r.pill);
    }
    var buttons = l.buttons || [];
    for (var bi = 0; bi < buttons.length; bi++) {
      var b = buttons[bi];
      if (String(b.id).indexOf("upgrade:") === 0) {
        continue;
      }
      if (b.price !== null && b.price !== undefined) {
        // footer button with a scrap price (REFUEL)
        var bc = buttonColors();
        ctx.fillStyle = b.enabled ? bc.bg : bc.bgDisabled;
        ctx.fillRect(b.x, b.y, b.w, b.h);
        ctx.fillStyle = b.enabled ? bc.border : bc.borderDisabled;
        ctx.fillRect(b.x, b.y, b.w, 1);
        ctx.fillRect(b.x, b.y + b.h - 1, b.w, 1);
        ctx.fillRect(b.x, b.y, 1, b.h);
        ctx.fillRect(b.x + b.w - 1, b.y, 1, b.h);
        var priceStr = String(b.price);
        var contentW = textWidth(b.label) + 4 + pillGlyphCols + 2 + textWidth(priceStr);
        var startX = b.x + Math.floor((b.w - contentW) / 2);
        var by = b.y + Math.floor((b.h - CHAR_H) / 2);
        var textCol = b.enabled ? bc.text : bc.textDisabled;
        drawText(b.label, startX, by, textCol);
        drawScrapMini(startX + textWidth(b.label) + 4, by - 2, !b.enabled);
        drawText(priceStr, startX + textWidth(b.label) + 4 + pillGlyphCols + 2, by, textCol);
      } else {
        drawButton(b, buttonColors());
      }
    }
  }

  function drawScreen(world, frame) {
    var s = frame.screen;
    var layout = screenLayout(world, frame);
    if (!s || !layout) {
      return;
    }
    if (s.kind === "result" || s.kind === "station" || s.kind === "menu") {
      ctx.fillStyle = "rgba(5, 6, 10, 0.72)";
      ctx.fillRect(0, 0, world.width, world.height);
    } else {
      ctx.fillStyle = "#05060a";
      ctx.fillRect(0, 0, world.width, world.height);
    }
    ctx.fillStyle = hudColors.panelBg;
    ctx.fillRect(layout.x, layout.y, layout.w, layout.h);
    ctx.fillStyle = hudColors.accent;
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
          : hudColors.accent;
    if (layout.kind === "station" && s.layout) {
      drawStationScreen(s, s.layout, titleColor, frame);
      return;
    }
    drawText(s.title || "", layout.titleX, layout.titleY, titleColor);
    if (layout.legend) {
      var lx = layout.legendX;
      for (var li = 0; li < layout.legend.length; li++) {
        var lentry = layout.legend[li];
        drawResourceMini(lentry[0], lx, layout.legendY, false);
        drawText(lentry[1], lx + miniIcon + 2, layout.legendY + 1, hudColors.text);
        lx += miniIcon + 2 + textWidth(lentry[1]) + 8;
      }
    }
    var lines = s.lines || [];
    for (var i = 0; i < lines.length; i++) {
      drawText(lines[i], layout.lineX, layout.lineY + i * layout.lineH, hudColors.text);
    }
    for (var kb = 0; kb < layout.buttons.length; kb++) {
      drawButton(layout.buttons[kb], buttonColors());
    }
  }

  function tutorialButton(layout, kind, ability) {
    for (var i = 0; i < layout.buttons.length; i++) {
      var b = layout.buttons[i];
      if (b.kind === kind && (ability === undefined || b.ability === ability)) {
        return b;
      }
    }
    return null;
  }

  function cockpitHighlight(layout, world, frame) {
    var ck = frame.cockpit || {};
    var name = ck.blink || "";
    if (name === "queue") {
      var qx = layout.slotStart - textWidth("Q") - 4;
      var qw = layout.slotStart + frame.hud.maxActions * (layout.slotW + layout.slotGap) - layout.slotGap - qx;
      return { x: qx - 2, y: layout.slotY - 3, w: qw + 4, h: layout.slotH + 6 };
    }
    if (name === "oxygen") {
      return {
        x: layout.o2LabelX - 2,
        y: layout.topY - 3,
        w: layout.o2ValueX + textWidth(String(frame.hud.oxygen)) - layout.o2LabelX + 4,
        h: 12,
      };
    }
    if (name === "fuel") {
      return {
        x: layout.fuelLabelX - 2,
        y: layout.topY - 3,
        w: layout.fuelValueX + textWidth(String(frame.hud.fuel)) - layout.fuelLabelX + 4,
        h: 12,
      };
    }
    if (name === "submit") {
      var submit = tutorialButton(layout, "submit");
      return submit ? { x: submit.x - 1, y: submit.y - 1, w: submit.w + 2, h: submit.h + 2 } : null;
    }
    if (name === "scrap") {
      return {
        x: layout.partsLabelX - 2,
        y: layout.topY - 3,
        w: layout.partsValueX + textWidth(String(frame.hud.parts)) - layout.partsLabelX + 4,
        h: 12,
      };
    }
    if (name === "scan") {
      var slot = tutorialButton(layout, "slot", "scan");
      return slot ? { x: slot.x - 1, y: slot.y - 1, w: slot.w + 2, h: slot.h + 2 } : null;
    }
    if (name === "laser") {
      var lslot = tutorialButton(layout, "slot", "laser");
      return lslot ? { x: lslot.x - 1, y: lslot.y - 1, w: lslot.w + 2, h: lslot.h + 2 } : null;
    }
    return null;
  }

  function dimExcept(world, rect) {
    var w = world.width;
    var h = world.height;
    ctx.fillStyle = "rgba(5, 6, 10, 0.55)";
    if (!rect) {
      ctx.fillRect(0, 0, w, h);
      return;
    }
    ctx.fillRect(0, 0, w, rect.y);
    ctx.fillRect(0, rect.y + rect.h, w, h - rect.y - rect.h);
    ctx.fillRect(0, rect.y, rect.x, rect.h);
    ctx.fillRect(rect.x + rect.w, rect.y, w - rect.x - rect.w, rect.h);
  }

  function outlineRect(x, y, w, h, color) {
    ctx.fillStyle = color;
    ctx.fillRect(x, y, w, 1);
    ctx.fillRect(x, y + h - 1, w, 1);
    ctx.fillRect(x, y, 1, h);
    ctx.fillRect(x + w - 1, y, 1, h);
  }

  function drawCockpitCue(world, frame, layout) {
    var ck = frame.cockpit || {};
    var name = ck.blink || "";
    if (!ck.blinkOn || (name !== "queue" && name !== "oxygen" && name !== "fuel" && name !== "submit" && name !== "scan" && name !== "laser" && name !== "scrap")) {
      return;
    }
    var rect = cockpitHighlight(layout, world, frame);
    if (rect) {
      outlineRect(rect.x, rect.y, rect.w, rect.h, hudColors.tutorial);
    }
  }

  function drawTutorialOverlay(world, frame, layout) {
    var t = frame.tutorial;
    if (!t || frame.screen) {
      return;
    }
    var color = hudColors.tutorial;
    var s = world.tileSize;
    var ox = -Math.round(world.camFracX * s);
    var oy = -Math.round(world.camFracY * s);
    var tiles = t.tiles || [];
    for (var i = 0; i < tiles.length; i++) {
      var tx = tiles[i].col * s + ox;
      var ty = tiles[i].row * s + oy;
      if ((t.step === "path" || t.step === "laser-target") && !t.blinkOn) {
        continue;
      }
      outlineRect(tx + 1, ty + 1, s - 3, s - 3, color);
    }
  }

  var app = Elm.Main.init();
  if (!document.body.contains(canvas)) {
    document.body.appendChild(canvas);
  }

  var SAVE_KEY = "spacea.run.v1";
  app.ports.saveState.subscribe(function (value) {
    try {
      if (value) {
        window.localStorage.setItem(SAVE_KEY, value);
      } else {
        window.localStorage.removeItem(SAVE_KEY);
      }
    } catch (e) {
      // storage unavailable: the game still runs without persistence
    }
  });

  app.ports.loadState.subscribe(function () {
    var raw = "";
    try {
      raw = window.localStorage.getItem(SAVE_KEY) || "";
    } catch (e) {
      raw = "";
    }
    app.ports.stateLoaded.send(raw);
  });

  var LEVEL_SAVE_KEY = "spacea.level.v1";
  app.ports.saveLevelState.subscribe(function (value) {
    try {
      if (value) {
        window.localStorage.setItem(LEVEL_SAVE_KEY, value);
      } else {
        window.localStorage.removeItem(LEVEL_SAVE_KEY);
      }
    } catch (e) {
      // storage unavailable: the game still runs without persistence
    }
  });

  app.ports.loadLevelState.subscribe(function () {
    var raw = "";
    try {
      raw = window.localStorage.getItem(LEVEL_SAVE_KEY) || "";
    } catch (e) {
      raw = "";
    }
    app.ports.levelStateLoaded.send(raw);
  });

  app.ports.downloadLevel.subscribe(function (payload) {
    try {
      var name = (payload && payload.name) || "level";
      var blob = new Blob([payload.content || ""], { type: "application/json" });
      var url = URL.createObjectURL(blob);
      var link = document.createElement("a");
      link.href = url;
      link.download = name + ".json";
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      URL.revokeObjectURL(url);
    } catch (e) {
      // download unavailable: nothing else to do
    }
  });

  var levelPicker = null;
  app.ports.pickLevel.subscribe(function () {
    if (!levelPicker) {
      levelPicker = document.createElement("input");
      levelPicker.type = "file";
      levelPicker.accept = "application/json,.json";
      levelPicker.style.display = "none";
      document.body.appendChild(levelPicker);
      levelPicker.addEventListener("change", function () {
        var file = levelPicker.files && levelPicker.files[0];
        if (!file) {
          return;
        }
        var reader = new FileReader();
        reader.onload = function () {
          app.ports.levelFile.send(String(reader.result || ""));
        };
        reader.readAsText(file);
        levelPicker.value = "";
      });
    }
    levelPicker.click();
  });

  var nameInput = null;
  var nameEditing = false;
  function ensureNameInput() {
    if (nameInput) {
      return nameInput;
    }
    nameInput = document.createElement("input");
    nameInput.type = "text";
    nameInput.style.position = "absolute";
    nameInput.style.display = "none";
    nameInput.style.boxSizing = "border-box";
    nameInput.style.padding = "0 2px";
    nameInput.style.margin = "0";
    nameInput.style.border = "1px solid " + hudColors.accent;
    nameInput.style.background = hudColors.panelBg;
    nameInput.style.color = hudColors.text;
    nameInput.style.fontFamily = "monospace";
    nameInput.style.zIndex = "10";
    nameInput.addEventListener("keydown", function (e) {
      if (e.key === "Enter") {
        e.preventDefault();
        commitName();
      } else if (e.key === "Escape") {
        e.preventDefault();
        cancelName();
      }
      e.stopPropagation();
    });
    nameInput.addEventListener("blur", function () {
      commitName();
    });
    document.body.appendChild(nameInput);
    return nameInput;
  }
  function commitName() {
    if (!nameEditing || !nameInput) {
      return;
    }
    var value = nameInput.value || "";
    nameEditing = false;
    nameInput.style.display = "none";
    app.ports.nameText.send(value);
  }
  function cancelName() {
    if (!nameInput) {
      return;
    }
    nameEditing = false;
    nameInput.style.display = "none";
    nameInput.blur();
  }
  function syncNameInput(frame, world) {
    if (!frame || !frame.editor || !frame.editor.editingName) {
      if (nameInput && nameInput.style.display !== "none") {
        nameInput.style.display = "none";
      }
      nameEditing = false;
      return;
    }
    var input = ensureNameInput();
    var rect = canvas.getBoundingClientRect();
    var scale = world && world.width ? rect.width / world.width : frame.scale || 1;
    var f = frame.editor.nameField;
    input.style.display = "block";
    input.style.left = rect.left + window.scrollX + f.x * scale + "px";
    input.style.top = rect.top + window.scrollY + f.y * scale + "px";
    input.style.width = f.w * scale + "px";
    input.style.height = f.h * scale + "px";
    input.style.fontSize = Math.max(8, Math.round(CHAR_H * scale)) + "px";
    if (document.activeElement !== input) {
      input.value = frame.editor.name || "";
    }
  }
  app.ports.editName.subscribe(function (editing) {
    ensureNameInput();
    if (editing) {
      nameEditing = true;
      nameInput.style.display = "block";
      nameInput.focus();
      nameInput.select();
    } else if (nameEditing) {
      commitName();
    }
  });

  var SETTINGS_KEY = "spacea.settings.v1";
  app.ports.settingsState.subscribe(function (value) {
    try {
      if (value) {
        window.localStorage.setItem(SETTINGS_KEY, value);
      } else {
        window.localStorage.removeItem(SETTINGS_KEY);
      }
    } catch (e) {
      // storage unavailable: the preference still applies to this session
    }
  });

  app.ports.loadSettings.subscribe(function () {
    var raw = "";
    try {
      raw = window.localStorage.getItem(SETTINGS_KEY) || "";
    } catch (e) {
      raw = "";
    }
    app.ports.settingsLoaded.send(raw);
  });

  var needFrames = false;
  var rafId = null;
  function frameTick(ts) {
    rafId = null;
    app.ports.frame.send(ts);
    if (needFrames && rafId === null) {
      rafId = requestAnimationFrame(frameTick);
    }
  }

  function sendViewport() {
    var vv = window.visualViewport;
    app.ports.viewportSize.send({
      width: Math.floor(vv ? vv.width : window.innerWidth),
      height: Math.floor(vv ? vv.height : window.innerHeight),
    });
  }

  window.addEventListener("resize", sendViewport);
  if (window.visualViewport) {
    window.visualViewport.addEventListener("resize", sendViewport);
  }
  sendViewport();

  var lastWorld = null;
  var lastFrame = null;
  var lastHud = null;
  var lastScreen = null;
  var lastScreenKind = "";
  var lastEditor = null;
  var panning = false;
  var touchPoints = {};
  var touchPanning = false;
  var multiTouch = false;
  var suppressClick = false;

  function touchCount() {
    return Object.keys(touchPoints).length;
  }

  function touchMidpoint() {
    var pts = Object.keys(touchPoints).map(function (id) {
      return touchPoints[id];
    });
    var a = pts[0];
    var b = pts[1];
    return {
      x: (a.x + b.x) / 2,
      y: (a.y + b.y) / 2,
    };
  }

  function touchPanAllowed() {
    if (lastScreenKind === "title" || lastScreenKind === "help") {
      return false;
    }
    if (lastFrame && lastFrame.map) {
      return false;
    }
    var mid = touchMidpoint();
    if (lastFrame && lastFrame.minimap && inside(lastFrame.minimap, mid.x, mid.y)) {
      return false;
    }
    return true;
  }

  function endTouch(e) {
    if (e.pointerType !== "touch") {
      return;
    }
    delete touchPoints[e.pointerId];
    if (touchPanning && touchCount() < 2) {
      touchPanning = false;
      app.ports.pan.send({ phase: "end", x: 0, y: 0 });
    }
    if (touchCount() === 0) {
      if (multiTouch) {
        suppressClick = true;
      }
      multiTouch = false;
    }
  }

  function endPan() {
    if (!panning) {
      return;
    }
    panning = false;
    app.ports.pan.send({ phase: "end", x: 0, y: 0 });
  }

  canvas.addEventListener("mousedown", function (e) {
    if (e.button === 1) {
      e.preventDefault();
    }
  });

  canvas.addEventListener("pointerdown", function (e) {
    if (e.pointerType === "touch") {
      if (touchCount() === 0) {
        suppressClick = false;
      }
      var tpos = pointerLogical(e);
      if (!tpos) {
        return;
      }
      touchPoints[e.pointerId] = tpos;
      if (touchCount() >= 2) {
        multiTouch = true;
        if (!touchPanning && touchPanAllowed()) {
          var mid = touchMidpoint();
          touchPanning = true;
          app.ports.tileHover.send(null);
          app.ports.pan.send({ phase: "start", x: mid.x, y: mid.y });
        }
      }
      return;
    }
    suppressClick = false;
    if (e.button !== 1 || e.pointerType !== "mouse") {
      return;
    }
    if (lastScreenKind === "title" || lastScreenKind === "help") {
      return;
    }
    var pos = pointerLogical(e);
    if (!pos) {
      return;
    }
    if (lastFrame && lastFrame.map) {
      return;
    }
    if (lastFrame && lastFrame.minimap && inside(lastFrame.minimap, pos.x, pos.y)) {
      return;
    }
    e.preventDefault();
    panning = true;
    try {
      canvas.setPointerCapture(e.pointerId);
    } catch (err) {
      // pointer capture is best effort
    }
    app.ports.tileHover.send(null);
    app.ports.pan.send({ phase: "start", x: pos.x, y: pos.y });
  });

  var tileLayer = null;
  var tileLayerCtx = null;
  var layerKey = null;
  var lastEditor = null;

  // Tile string codes (two chars per tile, row-major): kind/visibility code
  // 0 unseen, 1 empty, 2 debris, 5 station, 6 mineable debris, 7 ice;
  // followed by the rock variant digit (0-2) or, for mineable tiles, the
  // remaining cycle count (1-5: 5 intact, 1-4 the damaged sprites).
  function drawEditor(world, frame) {
    var ed = frame.editor;
    if (!ed) {
      return;
    }
    var s = world.tileSize;
    ctx.fillStyle = hudColors.bg;
    ctx.fillRect(0, ed.barY, world.width, world.height - ed.barY);
    ctx.fillStyle = hudColors.border;
    ctx.fillRect(0, ed.barY, world.width, 1);
    for (var i = 0; i < ed.palette.length; i++) {
      var p = ed.palette[i];
      var bg = p.armed ? hudColors.slotArmedBg : hudColors.slotBg;
      var border = p.armed ? hudColors.slotArmedBorder : hudColors.slotBorder;
      ctx.fillStyle = bg;
      ctx.fillRect(p.x, p.y, p.w, p.h);
      ctx.fillStyle = border;
      ctx.fillRect(p.x, p.y, p.w, 1);
      ctx.fillRect(p.x, p.y + p.h - 1, p.w, 1);
      ctx.fillRect(p.x, p.y, 1, p.h);
      ctx.fillRect(p.x + p.w - 1, p.y, 1, p.h);
      drawText(p.key, p.x + 1, p.y + 1, hudColors.text);
      var sx = p.x + 6;
      var sy = p.y + 2;
      if (p.id === "empty") {
        ctx.fillStyle = palette.empty;
        ctx.fillRect(sx, sy, s - 1, s - 1);
      } else if (p.id === "debris") {
        drawRock(sx, sy, 0, p.rot);
      } else if (p.id === "mineable") {
        drawMineableDebris(sx, sy, 0, 0, p.rot);
      } else if (p.id === "ice") {
        drawIce(sx, sy, 0, p.rot);
      } else if (p.id === "station") {
        drawStation(sx, sy, 0);
      } else if (p.id === "start") {
        ctx.fillStyle = palette.empty;
        ctx.fillRect(sx, sy, s - 1, s - 1);
        drawMask(shipMasks[rotKey(p.rot)], shipColors, sx, sy);
      } else if (p.id === "enemy") {
        drawMask(shipMasks[rotKey(p.rot)], enemyShipColors, sx, sy);
      } else if (p.id === "grid") {
        ctx.fillStyle = "#070a10";
        ctx.fillRect(sx, sy, s - 1, s - 1);
        ctx.fillStyle = "#3a4560";
        ctx.fillRect(sx, sy, s, 1);
        ctx.fillRect(sx, sy, 1, s);
        ctx.fillRect(sx + s - 1, sy, 1, s);
        ctx.fillRect(sx, sy + s - 1, s, 1);
        ctx.fillRect(sx + s / 2, sy, 1, s);
        ctx.fillRect(sx, sy + s / 2, s, 1);
      } else if (p.id === "spawner") {
        drawSpawnerPad(sx, sy, s);
        drawMask(shipMasks[rotKey(p.rot)], enemyShipColors, sx, sy);
      } else if (p.id === "cockpit" || p.id === "hull" || p.id === "engine" || p.id === "cargo") {
        drawFreighterPart(sx, sy, partDigit(p.id), null, p.rot || 0);
      }
    }
    for (var b = 0; b < ed.buttons.length; b++) {
      if (ed.buttons[b].id === "editor:rotate") {
        drawRotateButton(ed.buttons[b]);
      } else {
        drawButton(ed.buttons[b], buttonColors());
      }
    }
    if (ed.capValue) {
      var capX = 40;
      for (var cb = 0; cb < ed.buttons.length; cb++) {
        if (ed.buttons[cb].id === "editor:cap-inc") {
          capX = ed.buttons[cb].x + ed.buttons[cb].w + 4;
        }
      }
      drawText(String(ed.capValue), capX, ed.buttons[0].y + 3, hudColors.text);
    }
    drawEditorPreview(world, ed, s);
    var nf = ed.nameField;
    ctx.fillStyle = hudColors.panelBg;
    ctx.fillRect(nf.x, nf.y, nf.w, nf.h);
    ctx.fillStyle = ed.editingName ? hudColors.accent : hudColors.border;
    ctx.fillRect(nf.x, nf.y, nf.w, 1);
    ctx.fillRect(nf.x, nf.y + nf.h - 1, nf.w, 1);
    ctx.fillRect(nf.x, nf.y, 1, nf.h);
    ctx.fillRect(nf.x + nf.w - 1, nf.y, 1, nf.h);
    if (!ed.editingName) {
      var shown = (ed.name || "").toUpperCase();
      var maxChars = Math.max(1, Math.floor((nf.w - 4 + 1) / CHAR_STEP));
      drawText(shown.slice(0, maxChars), nf.x + 2, nf.y + Math.floor((nf.h - CHAR_H) / 2), ed.name ? hudColors.text : hudColors.muted);
    }
    if (ed.importError) {
      drawText("ERROR: " + String(ed.importError).toUpperCase(), 4, 4, hudColors.statusLost);
    }
  }

  function drawEditorPreview(world, ed, s) {
    if (ed.hoverCol === null || ed.hoverCol === undefined || ed.hoverRow === null || ed.hoverRow === undefined) {
      return;
    }
    var hc = ed.hoverCol;
    var hr = ed.hoverRow;
    var inCell = !!ed.hoverOk;
    var px = hc * s;
    var py = hr * s;
    var frameColor = inCell ? hudColors.accent : hudColors.statusLost;
    if (ed.armedId === "grid") {
      if (!inCell || ed.cellCount <= 1) {
        ctx.strokeStyle = hudColors.statusLost;
        ctx.lineWidth = 1;
        ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
        return;
      }
      ctx.fillStyle = "rgba(255, 100, 100, 0.35)";
      ctx.fillRect(px, py, s, s);
      ctx.strokeStyle = hudColors.statusLost;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
      return;
    }
    if (ed.armedId === "empty") {
      if (!inCell) {
        ctx.fillStyle = "rgba(127, 216, 255, 0.18)";
        ctx.fillRect(px, py, s, s);
      }
      ctx.strokeStyle = hudColors.accent;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
      return;
    }
    if (ed.armedId === "station") {
      if (!inCell) {
        ctx.strokeStyle = hudColors.statusLost;
        ctx.lineWidth = 1;
        ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
        return;
      }
      ctx.save();
      ctx.globalAlpha = 0.6;
      drawStation(px, py, 0);
      ctx.restore();
      ctx.strokeStyle = frameColor;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s * 2 - 1, s * 2 - 1);
      return;
    }
    if (ed.armedId === "start") {
      ctx.save();
      ctx.globalAlpha = 0.75;
      ctx.fillStyle = palette.empty;
      ctx.fillRect(px, py, s - 1, s - 1);
      drawMask(shipMasks[rotKey(ed.rot)], shipColors, px, py);
      ctx.restore();
      ctx.strokeStyle = frameColor;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
      return;
    }
    if (ed.armedId === "enemy") {
      ctx.save();
      ctx.globalAlpha = 0.75;
      ctx.fillStyle = palette.empty;
      ctx.fillRect(px, py, s - 1, s - 1);
      drawMask(shipMasks[rotKey(ed.rot)], enemyShipColors, px, py);
      ctx.restore();
      ctx.strokeStyle = frameColor;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
      return;
    }
    if (ed.armedId === "debris" || ed.armedId === "mineable" || ed.armedId === "ice" || ed.armedId === "spawner") {
      if (!inCell) {
        ctx.strokeStyle = hudColors.statusLost;
        ctx.lineWidth = 1;
        ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
        return;
      }
      ctx.save();
      ctx.globalAlpha = 0.65;
      if (ed.armedId === "debris") {
        drawRock(px, py, 0, ed.rot);
      } else if (ed.armedId === "mineable") {
        drawMineableDebris(px, py, 0, 0, ed.rot);
      } else if (ed.armedId === "spawner") {
        drawSpawnerPad(px, py, s);
        drawMask(shipMasks[rotKey(ed.rot)], enemyShipColors, px, py);
      } else {
        drawIce(px, py, 0, ed.rot);
      }
      ctx.restore();
      ctx.strokeStyle = frameColor;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
      return;
    }
    if (ed.armedId === "cockpit" || ed.armedId === "hull" || ed.armedId === "engine" || ed.armedId === "cargo") {
      if (!inCell) {
        ctx.strokeStyle = hudColors.statusLost;
        ctx.lineWidth = 1;
        ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
        return;
      }
      ctx.save();
      ctx.globalAlpha = 0.65;
      drawFreighterPart(px, py, partDigit(ed.armedId), null, ed.rot || 0);
      ctx.restore();
      ctx.strokeStyle = frameColor;
      ctx.lineWidth = 1;
      ctx.strokeRect(px + 0.5, py + 0.5, s - 1, s - 1);
    }
  }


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
      var second = tiles.charCodeAt(i + 1) - 48;
      var secondChar = tiles.charAt(i + 1);
      var letterRot = { a: 0, b: 1, c: 2, d: 3 }[secondChar];
      var startRot = { s: 0, t: 1, u: 2, v: 3 }[secondChar];
      if (startRot !== undefined) {
        ctx.fillStyle = palette.empty;
        ctx.fillRect(x, y, s - 1, s - 1);
        drawMask(shipMasks[rotKey(startRot)], shipColors, x, y);
      } else if (code === "9") {
        ctx.fillStyle = "#070a10";
        ctx.fillRect(x, y, s - 1, s - 1);
        ctx.fillStyle = "#1a2130";
        ctx.fillRect(x + s - 1, y, 1, s);
        ctx.fillRect(x, y + s - 1, s, 1);
      } else if (code === "2") {
        drawRock(x, y, variant, letterRot || 0);
      } else if (code === "3") {
        drawMask(shipMasks[rotKey(letterRot || 0)], enemyShipColors, x, y);
      } else if (code === "6") {
        drawMineableDebris(x, y, (col * 7 + row * 13) % 3, letterRot !== undefined ? 0 : second, letterRot || 0);
      } else if (code === "7") {
        drawIce(x, y, letterRot !== undefined ? 0 : second, letterRot || 0);
      } else if (code === "4") {
        var spawnedCount = letterRot !== undefined ? 0 : second;
        drawSpawnerPad(x, y, s);
        for (var sp = 0; sp < spawnedCount; sp++) {
          drawMask(shipMasks[rotKey(letterRot || 0)], enemyShipColors, x, y);
        }
      } else if (code === "5") {
        drawStation(x, y, tiles.charCodeAt(i + 1) - 48);
      } else if (code === "8") {
        var partValue = parseInt(tiles.charAt(i + 1), 16);
        if (isNaN(partValue)) {
          partValue = 0;
        }
        var rows = Math.floor(tiles.length / 2 / cols);
        var links = freighterLinks(tiles, cols, rows, col, row, partValueMask(partValue));
        drawFreighterPart(x, y, partValue % 4, links, Math.floor(partValue / 4));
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
    if (e.pointerType === "touch") {
      if (touchPoints[e.pointerId]) {
        var tpos = pointerLogical(e);
        if (tpos) {
          touchPoints[e.pointerId] = tpos;
          if (touchPanning && touchCount() >= 2) {
            var mid = touchMidpoint();
            app.ports.pan.send({ phase: "move", x: mid.x, y: mid.y });
          }
        }
      }
      return;
    }
    if (e.pointerType !== "mouse") {
      return;
    }
    if (panning) {
      var panPos = pointerLogical(e);
      if (panPos) {
        app.ports.pan.send({ phase: "move", x: panPos.x, y: panPos.y });
      }
      return;
    }
    if (lastScreen || (lastFrame && lastFrame.dialogue)) {
      app.ports.tileHover.send(null);
      return;
    }
    if (lastEditor) {
      var epos = pointerLogical(e);
      if (epos && epos.y < lastEditor.barY) {
        app.ports.tileHover.send({ col: Math.floor(epos.x / lastWorld.tileSize), row: Math.floor(epos.y / lastWorld.tileSize) });
      } else {
        app.ports.tileHover.send(null);
      }
      return;
    }
    if (lastFrame && lastFrame.map) {
      app.ports.tileHover.send(null);
      return;
    }
    var pos = pointerLogical(e);
    if (!pos) {
      app.ports.tileHover.send(null);
      return;
    }
    var zone = lastFrame && lastFrame.minimap;
    if (zone && inside(zone, pos.x, pos.y)) {
      app.ports.tileHover.send(null);
      return;
    }
    if (lastHud && lastHud.tabs && hitButton(lastHud.tabs, pos.x, pos.y)) {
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
    if (panning || touchPanning) {
      return;
    }
    app.ports.tileHover.send(null);
  });

  canvas.addEventListener("pointerup", function (e) {
    endTouch(e);
    if (e.button === 1) {
      endPan();
    }
  });

  canvas.addEventListener("pointercancel", function (e) {
    endTouch(e);
    endPan();
  });
  canvas.addEventListener("lostpointercapture", endPan);

  // The ship is drawn as a tile-size mask at floor(shipX), floor(shipY) on the
  // playing screen; only then does a click inside that rect count as a ship tap.
  function shipHit(f, screen, world, pos) {
    if (!f || !world || screen || f.screen) {
      return false;
    }
    var size = world.tileSize;
    var x = Math.floor(f.shipX);
    var y = Math.floor(f.shipY);
    return pos.x >= x && pos.x < x + size && pos.y >= y && pos.y < y + size;
  }

  canvas.addEventListener("click", function (e) {
    if (suppressClick) {
      suppressClick = false;
      return;
    }
    var pos = pointerLogical(e);
    if (!pos) {
      return;
    }
    if (!(lastFrame && lastFrame.map)) {
      app.ports.shipTap.send(shipHit(lastFrame, lastScreen, lastWorld, pos));
    }
    if (!lastScreen && lastFrame && lastFrame.dialogue) {
      app.ports.dialogueTap.send("tap");
      app.ports.tileHover.send(null);
      return;
    }
    if (lastFrame && lastFrame.map) {
      var mp = lastFrame.map;
      if (inside(mp.close, pos.x, pos.y) || !inside(mp, pos.x, pos.y)) {
        app.ports.mapAction.send("close");
      }
      app.ports.tileHover.send(null);
      return;
    }
    if (lastFrame && lastFrame.minimap && inside(lastFrame.minimap, pos.x, pos.y)) {
      app.ports.mapAction.send("open");
      app.ports.tileHover.send(null);
      return;
    }
    if (lastEditor) {
      var ebtn = hitButton(lastEditor.buttons || [], pos.x, pos.y);
      if (!ebtn && lastEditor.palette) {
        for (var pi = 0; pi < lastEditor.palette.length; pi++) {
          var pal = lastEditor.palette[pi];
          if (inside(pal, pos.x, pos.y)) {
            app.ports.screenAction.send("editor:kind:" + pal.id);
            app.ports.tileHover.send(null);
            return;
          }
        }
      }
      if (!ebtn && lastEditor.nameField && inside(lastEditor.nameField, pos.x, pos.y)) {
        app.ports.screenAction.send("editor:name");
        app.ports.tileHover.send(null);
        return;
      }
      if (ebtn && ebtn.enabled) {
        app.ports.screenAction.send(ebtn.id);
      } else if (pos.y < lastEditor.barY) {
        var es = lastWorld ? lastWorld.tileSize : 16;
        var ecols = lastWorld ? Math.floor(lastWorld.width / es) : 0;
        var erows = Math.floor(lastEditor.barY / es);
        var ecol = Math.floor(pos.x / es);
        var erow = Math.floor(pos.y / es);
        if (ecol >= 0 && erow >= 0 && ecol < ecols && erow < erows) {
          app.ports.tileTap.send({ col: ecol, row: erow });
        }
      }
      app.ports.tileHover.send(null);
      return;
    }
    if (lastScreen) {
      var screenBtn = hitButton(lastScreen.buttons, pos.x, pos.y);
      if (screenBtn && screenBtn.enabled) {
        app.ports.screenAction.send(screenBtn.id || screenBtn.label);
      }
      app.ports.tileHover.send(null);
      return;
    }
    if (!lastHud) {
      return;
    }
    var tabBtn = hitButton(lastHud.tabs || [], pos.x, pos.y);
    if (tabBtn) {
      if (tabBtn.enabled) {
        app.ports.hudAction.send(tabBtn.label);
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

  window.addEventListener("keydown", function (e) {
    if (e.ctrlKey || e.metaKey || e.altKey) {
      return;
    }
    var key = e.code;
    if (key === "Digit1" || key === "Numpad1") {
      app.ports.keyAction.send("1");
    } else if (key === "Digit2" || key === "Numpad2") {
      app.ports.keyAction.send("2");
    } else if (key === "Digit3" || key === "Numpad3") {
      app.ports.keyAction.send("3");
    } else if (key === "Digit4" || key === "Numpad4") {
      app.ports.keyAction.send("4");
    } else if (key === "Digit5" || key === "Numpad5") {
      app.ports.keyAction.send("5");
    } else if (key === "Digit6" || key === "Numpad6") {
      app.ports.keyAction.send("6");
    } else if (key === "Digit7" || key === "Numpad7") {
      app.ports.keyAction.send("7");
    } else if (key === "Digit8" || key === "Numpad8") {
      app.ports.keyAction.send("8");
    } else if (key === "Digit9" || key === "Numpad9") {
      app.ports.keyAction.send("9");
    } else if (key === "Digit0" || key === "Numpad0") {
      app.ports.keyAction.send("0");
    } else if (key === "Minus" || key === "NumpadSubtract") {
      app.ports.keyAction.send("-");
    } else if (key === "Space") {
      e.preventDefault();
      app.ports.keyAction.send("submit");
    } else if (key === "KeyM") {
      app.ports.keyAction.send("map");
    } else if (key === "KeyR") {
      app.ports.keyAction.send("rotate");
    } else if (key === "Escape") {
      app.ports.keyAction.send("escape");
    }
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
    lastScreenKind = screenKind;
    if (screenKind === "title" || screenKind === "help" || screenKind === "levels") {
      lastHud = null;
      lastEditor = null;
      lastScreen = screenLayout(world, frame);
      drawScreen(world, frame);
      syncNameInput(null, world);
      return;
    }
    lastScreen = screenKind === "result" || screenKind === "station" || screenKind === "menu" ? screenLayout(world, frame) : null;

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

    if (frame.editor) {
      lastHud = null;
      lastScreen = null;
      lastEditor = frame.editor;
      drawEditor(world, frame);
      syncNameInput(frame, world);
      return;
    }
    lastEditor = null;
    syncNameInput(null, world);

    // ability markers (committed scans and the armed hover marker)
    var marks = frame.marks || [];
    var markAt = {};
    for (var m = 0; m < marks.length; m++) {
      var mark = marks[m];
      markAt[mark.col + "," + mark.row] = true;
      var mx = mark.col * s + ox;
      var my = mark.row * s + oy;
      var mcolor = mark.bright ? "#f4f8ff" : "rgba(127, 216, 255, 0.85)";
      if (mark.kind === "ping") {
        drawPingIcon(mx + Math.floor((s - 9) / 2), my + Math.floor((s - 9) / 2), mcolor);
      } else if (mark.kind === "laser") {
        drawLaserIcon(mx + Math.floor((s - 9) / 2), my + Math.floor((s - 9) / 2), mcolor);
      } else {
        drawScanIcon(mx + Math.floor((s - 9) / 2), my + Math.floor((s - 9) / 2), mcolor);
      }
    }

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
        if (!markAt[p.col + "," + p.row]) {
          drawArrow(p.col * s + ox, p.row * s + oy, p.dir, "#f4f8ff");
        }
      });

      frame.hoverPath.forEach(function (p) {
        if (!markAt[p.col + "," + p.row]) {
          drawArrow(p.col * s + ox, p.row * s + oy, p.dir, "rgba(127, 216, 255, 0.7)");
        }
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

    // build preview: the armed part drawn dim on the hovered tile, outlined
    // cyan when the tile can take it and red when it cannot.
    if (frame.buildPreview) {
      var bp = frame.buildPreview;
      var bpx = bp.col * s + ox;
      var bpy = bp.row * s + oy;
      var digit = { cockpit: 0, hull: 1, engine: 2, cargo: 3 }[bp.kind];
      if (typeof digit !== "number") {
        digit = 1;
      }
      var tiles8 = world.tiles || "";
      var cols8 = Math.floor(world.width / s);
      var rows8 = Math.floor(tiles8.length / 2 / cols8);
      var digitIndex = { cockpit: 0, hull: 1, engine: 2, cargo: 3 };
      var kindIndex = digitIndex[bp.kind];
      if (typeof kindIndex !== "number") {
        kindIndex = 1;
      }
      var previewValue = ((bp.rot || 0) % 4) * 4 + kindIndex;
      var bpLinks = freighterLinks(tiles8, cols8, rows8, bp.col, bp.row, partValueMask(previewValue));
      ctx.save();
      ctx.globalAlpha = bp.ok ? 0.7 : 0.35;
      drawFreighterPart(bpx, bpy, digit, bpLinks, bp.rot || 0);
      ctx.restore();
      ctx.fillStyle = bp.ok ? hudColors.accent : hudColors.statusLost;
      ctx.fillRect(bpx, bpy, s, 1);
      ctx.fillRect(bpx, bpy + s - 1, s, 1);
      ctx.fillRect(bpx, bpy, 1, s);
      ctx.fillRect(bpx + s - 1, bpy, 1, s);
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

    // warm/cold ping flash on the ship
    if (frame.cue && frame.cue.kind === "ping") {
      drawPingCue(frame.cue, s);
    }

    if (frame.logFlights && frame.logFlights.length > 0) {
      drawLogFlights(world, frame);
    }

    if (frame.log && frame.log.length > 0) {
      drawPickupLog(world, frame);
    }

    if (frame.stationArrow) {
      var arrow = frame.stationArrow;
      var arrowDir = { left: "W", right: "E", top: "N", bottom: "S" }[arrow.side];
      // drawArrow offsets by 4 px inside the tile; subtract it so the 7x7
      // mask's visible box starts at (arrow.x, arrow.y) as Elm clamped it.
      drawArrow(arrow.x - 4, arrow.y - 4, arrowDir, hudColors.tutorial);
    }

    drawMinimap(world, frame);

    // HUD bar
    var layout = hudLayout(world, frame);
    lastHud = layout;
    ctx.fillStyle = hudColors.bg;
    ctx.fillRect(0, layout.barY, world.width, layout.hudH);
    ctx.fillStyle = hudColors.border;
    ctx.fillRect(0, layout.barY, world.width, 1);

    if (frame.dialogue) {
      drawDialogueBox(world, frame, layout);
      drawDebugPanel(world, frame);
      drawMinimap(world, frame);
      if (lastScreen) {
        drawScreen(world, frame);
      }
      return;
    }

    var topY = layout.topY;
    var iconY = topY - Math.floor((miniIcon - CHAR_H) / 2);
    if (layout.fuelShown) {
      drawResourceMini("fuel", layout.fuelLabelX, iconY, false);
      drawGauge(layout.fuelGaugeX, topY, frame.hud.fuel, frame.hud.maxFuel, frame.hud.fuelFlash ? flashColor(hudColors.fuelFill, frame.hud.flashProgress) : hudColors.fuelFill, layout.cells);
      drawText(String(frame.hud.fuel), layout.fuelValueX, topY, hudColors.text);
    }

    if (layout.oxygenShown) {
      drawResourceMini("oxygen", layout.o2LabelX, iconY, false);
      drawGauge(layout.o2GaugeX, topY, frame.hud.oxygen, frame.hud.maxOxygen, frame.hud.oxygenFlash ? flashColor(hudColors.oxygenFill, frame.hud.flashProgress) : hudColors.oxygenFill, layout.cells);
      drawText(String(frame.hud.oxygen), layout.o2ValueX, topY, hudColors.text);
    }

    if (layout.statsShown) {
      drawResourceMini("scrap", layout.partsLabelX, iconY, false);
      drawText(String(frame.hud.parts), layout.partsValueX, topY, hudColors.text);

      drawText("TURN", layout.turnLabelX, topY, hudColors.text);
      drawText(String(frame.hud.turn), layout.turnValueX, topY, hudColors.text);
    }

    for (var i = 0; i < layout.buttons.length; i++) {
      var button = layout.buttons[i];
      if (button.kind === "slot") {
        drawSlot(button);
      } else if (button.kind === "submit") {
        drawSubmitButton(button);
      } else if (button.kind === "part") {
        drawPartButton(button);
      } else if (button.kind === "rotate") {
        drawRotateButton(button);
      } else if (button.kind === "tab") {
        drawTab(button);
      } else {
        drawButton(button, buttonColors());
      }
    }

    if (layout.buildMode) {
      drawText(layout.placedText, layout.placedX, layout.placedY, hudColors.text);
    }

    if (layout.queueShown) {
      drawText("Q", layout.slotLabelX, layout.slotY + 1, hudColors.text);
      for (var j = 0; j < frame.hud.maxActions; j++) {
        var slotX = layout.slotStart + j * (layout.slotW + layout.slotGap);
        var active = frame.hud.activeSlot === j;
        ctx.fillStyle = active ? "#2a4a6a" : hudColors.gaugeEmpty;
        ctx.fillRect(slotX, layout.slotY, layout.slotW, layout.slotH);
        ctx.fillStyle = active ? hudColors.accent : hudColors.gaugeBorder;
        ctx.fillRect(slotX, layout.slotY, layout.slotW, 1);
        ctx.fillRect(slotX, layout.slotY + layout.slotH - 1, layout.slotW, 1);
        ctx.fillRect(slotX, layout.slotY, 1, layout.slotH);
        ctx.fillRect(slotX + layout.slotW - 1, layout.slotY, 1, layout.slotH);
        var label = frame.hud.queue[j];
        if (label === "Scan") {
          drawScanIcon(
            slotX + Math.floor((layout.slotW - 9) / 2),
            layout.slotY + Math.floor((layout.slotH - 9) / 2),
            hudColors.text
          );
        } else if (label === "Ping") {
          drawPingIcon(
            slotX + Math.floor((layout.slotW - 9) / 2),
            layout.slotY + Math.floor((layout.slotH - 9) / 2),
            hudColors.text
          );
        } else if (label === "Laser") {
          drawLaserIcon(
            slotX + Math.floor((layout.slotW - 9) / 2),
            layout.slotY + Math.floor((layout.slotH - 9) / 2),
            hudColors.text
          );
        } else if (label) {
          var lw = textWidth(label);
          drawText(
            label,
            slotX + Math.floor((layout.slotW - lw) / 2),
            layout.slotY + 1,
            hudColors.text
          );
        }
      }
    }

    if (frame.hud.status) {
      var statusColor =
        frame.hud.status === "DOCKED" ? hudColors.statusWon : hudColors.statusLost;
      drawText(frame.hud.status, layout.statusX, layout.statusY, statusColor);
    }

    var ck = frame.cockpit || {};
    if (ck.dim) {
      dimExcept(world, cockpitHighlight(layout, world, frame));
    }

    drawDebugPanel(world, frame);
    drawTutorialOverlay(world, frame, layout);
    drawCockpitCue(world, frame, layout);
    drawIconFlights(world, frame, layout);

    if (lastScreen) {
      drawScreen(world, frame);
    }
    drawMapOverlay(world, frame);
  });
})();
