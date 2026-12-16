function (el, x) {
  // Controller for the main knowledge graph (graph.qmd): topic, code title, and layer
  // focus; node and edge selection; the layered view; full screen; phone sizing; and the
  // linked connections table.
  // visNetwork keeps the vis.Network on an inner element named "graph" + the widget id
  var canvasBox = document.getElementById("graph" + el.id);
  var net = canvasBox.chart;
  var nodesDS = net.body.data.nodes;
  var edgesDS = net.body.data.edges;
  var base = {}, ebase = {};
  nodesDS.get().forEach(function (n) { base[n.id] = n; });
  edgesDS.get().forEach(function (e) { ebase[e.id] = e; });

  // picked: the laws whose connections are highlighted, oldest first. A plain click picks one;
  // Ctrl-click adds another, but only one already highlighted, so the picks form one network
  var state = { topics: [], title: "", layer: "", picked: [], note: "", edge: null, view: "network", full: false, cases: true };
  var FADE = "#e4e7ec", FADE_BORDER = "#cdd2d9", FADE_TEXT = "#b4bac3", INK = "#1b2a41";

  var phoneMQ = window.matchMedia("(max-width: 767.98px)");
  function isPhone() { return phoneMQ.matches; }

  // htmlwidgets refits the graph on every window resize. On phones the address bar showing
  // or hiding fires one, which would throw away the reader's zoom, so only a width change refits.
  var realFit = net.fit.bind(net);
  var fitWidth = el.clientWidth;
  net.fit = function (opts) {
    if (el.clientWidth === fitWidth) return;
    fitWidth = el.clientWidth;
    realFit(opts);
  };

  function hideHistoric() { return window.wikiHideHistoric ? window.wikiHideHistoric() : false; }

  // line widths (_includes/site.html): a picked line or the selected law's lines are wider,
  // loose links narrower, and the crowded layered view's lines thinner
  var sizeLines = window.wikiGraphLines ? window.wikiGraphLines(net, function (id) {
    var e = ebase[id], loose = e.relation === "related" ? 0.65 : 1;
    if (id === state.edge) return 1.9;
    if (isPicked(e.from) || isPicked(e.to)) return 1.4 * loose;
    return (state.view === "layers" ? 0.6 : 1) * loose;
  }) : function () {};

  // a node is off the canvas when the current-law switch hides it or court cases are switched off
  function isHidden(n) { return !!((hideHistoric() && n.historic) || (!state.cases && n.kind === "case")); }

  function matches(n) {
    if (!n) return false;
    // a node matches a topic under its lead topic or any other (n.topics is space-separated)
    if (state.topics.length && !state.topics.some(function (t) { return (" " + n.topics + " ").indexOf(" " + t + " ") >= 0; })) return false;
    if (state.title && ("," + n.titles + ",").indexOf("," + state.title + ",") < 0) return false;
    if (state.layer && n.layer !== state.layer) return false;
    return true;
  }
  function focusActive() { return state.topics.length || state.title || state.layer; }

  function nodeColor(c) {
    return { background: c, border: c, highlight: { background: c, border: INK }, hover: { background: c, border: INK } };
  }
  var faded = { background: FADE, border: FADE_BORDER, highlight: { background: FADE, border: INK }, hover: { background: FADE, border: FADE_BORDER } };

  function isPicked(id) { return state.picked.indexOf(id) >= 0; }
  function lastPicked() { return state.picked[state.picked.length - 1] || null; }

  // which nodes count as in view: focus filters, then the picked laws and all they connect to
  function neighborhood() {
    if (!state.picked.length) return null;
    var near = {};
    state.picked.forEach(function (id) {
      near[id] = true;
      net.getConnectedNodes(id).forEach(function (other) { near[other] = true; });
    });
    return near;
  }
  function isLit(id, near) {
    return isPicked(id) || (matches(base[id]) && !isHidden(base[id]) && (!near || !!near[id]));
  }

  // the picks still connected to the first one, through each other
  function linked(ids) {
    var keep = ids.slice(0, 1), grew = true;
    while (grew) {
      grew = false;
      ids.forEach(function (id) {
        if (keep.indexOf(id) < 0 && net.getConnectedNodes(id).some(function (o) { return keep.indexOf(o) >= 0; })) {
          keep.push(id);
          grew = true;
        }
      });
    }
    return ids.filter(function (id) { return keep.indexOf(id) >= 0; });
  }

  function apply() {
    var near = neighborhood();
    nodesDS.update(Object.keys(base).map(function (id) {
      var n = base[id], on = isLit(id, near);
      return { id: id, hidden: isHidden(n), color: on ? nodeColor(n.basecolor) : faded,
               font: { color: on ? INK : FADE_TEXT } };
    }));
    edgesDS.update(Object.keys(ebase).map(function (id) {
      var e = ebase[id], a = base[e.from], b = base[e.to];
      var on = near ? (isPicked(e.from) || isPicked(e.to))
                    : (!focusActive() || matches(a) || matches(b));
      // in the layered view, thematic links recede so the dependency chains stand out
      if (on && !near && state.view === "layers" && e.relation === "related") on = false;
      if (id === state.edge) on = true;
      return { id: id, hidden: isHidden(a) || isHidden(b),
               color: { color: on ? e.basecolor : "rgba(205,210,217,0.35)", highlight: e.basecolor, hover: e.basecolor } };
    }));
    sizeLines();
    syncControls();
    showInfo();
    drawTable();
  }

  // controls ------------------------------------------------------------------
  var root = document.getElementById("graph-controls");
  var stage = document.getElementById("graph-stage");

  function syncControls() {
    if (!root) return;
    root.querySelectorAll("[data-topic]").forEach(function (b) {
      var on = state.topics.indexOf(b.getAttribute("data-topic")) >= 0;
      b.classList.toggle("active", on);
      b.setAttribute("aria-pressed", on ? "true" : "false");
    });
    root.querySelector("#graph-title").value = state.title;
    root.querySelector("#graph-layer").value = state.layer;
    root.querySelector("#graph-find").value = lastPicked() || "";
    root.querySelectorAll("[data-view]").forEach(function (b) {
      b.classList.toggle("active", b.getAttribute("data-view") === state.view);
    });
    var full = document.getElementById("graph-full");
    if (full) {
      full.textContent = state.full ? "Close full screen" : "Full screen";
      full.setAttribute("aria-pressed", state.full ? "true" : "false");
    }
  }

  if (root) {
    root.querySelectorAll("[data-topic]").forEach(function (b) {
      b.addEventListener("click", function () {
        var d = b.getAttribute("data-topic"), i = state.topics.indexOf(d);
        if (i >= 0) state.topics.splice(i, 1); else state.topics.push(d);
        apply();
      });
    });
    root.querySelector("#graph-title").addEventListener("change", function (e) { state.title = e.target.value; apply(); });
    root.querySelector("#graph-layer").addEventListener("change", function (e) { state.layer = e.target.value; apply(); });
    root.querySelector("#graph-find").addEventListener("change", function (e) { select(e.target.value || null, true); });
    var casesBox = root.querySelector("#graph-cases");
    if (casesBox) casesBox.addEventListener("change", function () {
      state.cases = casesBox.checked;
      dropHidden();
      if (state.view === "layers") layerLayout();
      apply();
    });
    root.querySelector("#graph-reset").addEventListener("click", function () {
      state.topics = []; state.title = ""; state.layer = "";
      pick([]); fitView(true);
    });
    root.querySelectorAll("[data-view]").forEach(function (b) {
      b.addEventListener("click", function () { setView(b.getAttribute("data-view")); });
    });
  }
  var fullBtn = document.getElementById("graph-full");
  if (fullBtn) fullBtn.addEventListener("click", function () { setFull(!state.full); });

  // show these laws' connections
  function pick(ids) {
    state.picked = ids;
    state.edge = null;
    state.note = "";
    if (ids.length) net.selectNodes(ids); else net.unselectAll();
    apply();
  }

  function select(id, zoom) {
    var ok = id && base[id];
    pick(ok ? [id] : []);
    if (ok && zoom) net.focus(id, { scale: 0.9, animation: true });
  }

  function unpick(id) { pick(linked(state.picked.filter(function (p) { return p !== id; }))); }

  // Ctrl-click: add a highlighted law's connections to those shown, or take a picked law's away
  function toggle(id) {
    if (isPicked(id)) return unpick(id);
    if (!state.picked.length || isLit(id, neighborhood())) return pick(state.picked.concat([id]));
    pick(state.picked);
    state.note = "<strong>" + base[id].label + "</strong> isn't linked to what you've picked, so it can't be added. A plain click starts over from it.";
    showInfo();
  }

  // picks that a switch has just hidden come off, with any they alone had linked in
  function dropHidden() {
    var left = linked(state.picked.filter(function (id) { return !isHidden(base[id]); }));
    if (left.length !== state.picked.length) pick(left);
  }

  // A tap or click picks a statute, or a line to explain it, or clears both on empty canvas.
  // Ctrl (Command on a Mac) adds instead; on a touch screen, so does pressing and holding a
  // highlighted statute.
  net.on("click", function (p) {
    var ev = p.event || {}, src = ev.srcEvent || {};
    var id = net.getNodeAt(p.pointer.DOM);
    var held = ev.type === "press" && ev.pointerType === "touch" && state.picked.length && id && !isPicked(id) && isLit(id, neighborhood());
    var add = src.ctrlKey || src.metaKey || held;
    if (id) { if (add) toggle(id); else select(id, false); }
    else if (p.edges.length) { state.edge = p.edges[0]; state.note = ""; apply(); }
    else if (add) pick(state.picked);
    else if (state.picked.length || state.edge) select(null, false);
  });
  net.on("doubleClick", function (p) {
    if (p.nodes.length) window.location.href = base[p.nodes[0]].url;
  });

  // the selected statute or line, described beside the graph (a bottom sheet on phones)
  function showInfo() {
    var box = document.getElementById("graph-info");
    if (!box) return;
    var e = state.edge && ebase[state.edge];
    var close = "<button type=\"button\" class=\"graph-info-close\" aria-label=\"Close\">&times;</button>";
    box.classList.toggle("has-selection", !!(state.picked.length || e));
    if (e) {
      var a = base[e.from], b = base[e.to];
      box.innerHTML = close +
        "<div class=\"graph-info-head\"><svg class=\"rel-arrow\" viewBox=\"0 0 54 18\" aria-hidden=\"true\">" +
        (e.relation === "related"
          ? "<path d=\"M1 9H53\" stroke=\"" + e.basecolor + "\" stroke-width=\"4\" stroke-dasharray=\"9 6\"/>"
          : "<path d=\"M1 9H38\" stroke=\"" + e.basecolor + "\" stroke-width=\"4\"/><path d=\"M34 1L53 9L34 17Z\" fill=\"" + e.basecolor + "\"/>") +
        "</svg>" +
        "<strong>" + a.label + " " + e.relation_label + " " + b.label + "</strong></div>" +
        "<p>" + e.note + "</p>" +
        "<p class=\"graph-info-links\">Open <a href=\"" + a.url + "\">" + a.label + "</a> or <a href=\"" + b.url + "\">" + b.label + "</a></p>";
    } else if (state.picked.length) {
      var n = base[lastPicked()];
      var count = net.getConnectedEdges(n.id).length;
      var touch = window.matchMedia("(hover: none)").matches, mac = /Mac/.test(navigator.platform);
      // with more than one law picked, list them, each with a button to take it off
      var several = state.picked.length < 2 ? "" :
        "<p class=\"graph-picks-label\">Showing the connections of:</p><div class=\"graph-picks\">" +
        state.picked.map(function (id) {
          return "<button type=\"button\" class=\"graph-pick-chip\" data-unpick=\"" + id + "\" title=\"Take this one off\">" +
            "<span class=\"swatch\" style=\"background:" + base[id].basecolor + "\"></span>" + base[id].label + " <span aria-hidden=\"true\">&times;</span></button>";
        }).join("") + "</div>";
      var hint = state.note ||
        (touch ? "Press and hold" : mac ? "Hold Command and click" : "Hold Ctrl and click") + " another highlighted law to add its connections to the ones shown.";
      box.innerHTML = close + several +
        "<div class=\"graph-info-head\"><span class=\"swatch\" style=\"background:" + n.basecolor + "\"></span>" +
        "<strong>" + n.fulltitle + "</strong></div>" +
        "<div class=\"graph-info-meta\">" + n.year + " · " + n.status_label + " · " + n.layer_label + " · " + n.topic_label + "</div>" +
        "<p>" + n.blurb + "</p>" +
        "<p class=\"graph-info-links\"><a href=\"" + n.url + "\">" + (n.kind === "case" ? "Open the case page" : "Open the wiki page") + "</a>" +
        (n.official ? " · <a href=\"" + n.official + "\" target=\"_blank\" rel=\"noopener\">" +
          (n.kind === "case" ? "Read the opinion" : "Read the official text") + "</a>" : "") +
        " · " + count + " connection" + (count === 1 ? "" : "s") + "</p>" +
        "<p class=\"graph-info-hint" + (state.note ? " is-note" : "") + "\">" + hint + "</p>";
    } else {
      box.innerHTML = "<p class=\"graph-info-empty\">Select a statute to see what it is and to filter the table below to its connections. " +
        "Select a line to see why two statutes are linked. Double-click or double-tap a statute to open its page.</p>";
    }
    var btn = box.querySelector(".graph-info-close");
    if (btn) btn.addEventListener("click", function () { select(null, false); });
    box.querySelectorAll("[data-unpick]").forEach(function (b) {
      b.addEventListener("click", function () { unpick(b.getAttribute("data-unpick")); });
    });
  }

  // The hover popup opens to the right of the pointer; near the window's right or bottom
  // edge, move it back inside.
  net.on("showPopup", function () {
    var tip = Array.prototype.filter.call(canvasBox.children, function (d) { return d.style.position === "fixed"; })[0];
    if (!tip) return;
    var r = tip.getBoundingClientRect(), gap = 8;
    if (r.right > window.innerWidth - gap) tip.style.left = Math.max(gap, r.left - r.width - 20) + "px";
    if (r.bottom > window.innerHeight - gap) tip.style.top = Math.max(gap, window.innerHeight - gap - r.height) + "px";
  });

  // sizing: desktop, phone, and full screen ----------------------------------------
  var DESKTOP_H = el.style.height || "760px";

  function targetHeight() {
    if (state.full) {
      // fill the screen below the controls
      return Math.max(280, Math.floor(window.innerHeight - el.getBoundingClientRect().top - 8)) + "px";
    }
    if (isPhone()) {
      // the network is wider than tall, so a squarish canvas wastes less space; the layered
      // view is a tall stack and gets most of the screen
      if (state.view === "layers") return Math.max(360, Math.round(window.innerHeight * 0.75)) + "px";
      return Math.max(340, Math.min(Math.round(el.clientWidth * 1.2), Math.round(window.innerHeight * 0.62))) + "px";
    }
    return state.view === "layers" ? "1150px" : DESKTOP_H;
  }

  // size the widget container itself, so nothing below the graph is overlapped
  function resize() {
    var h = targetHeight();
    if (el.style.height === h) return false;
    el.style.height = h;
    net.setSize("100%", "100%");
    net.redraw();
    return true;
  }

  function fitView(animate) {
    var anim = animate ? { duration: 300 } : false;
    if (state.view === "layers" && isPhone() && bands.length) {
      // on a phone, fit the bands' width and start at the top of the stack
      var half = (cols() * COL_W) / 2 + 60;
      var scale = canvasBox.clientWidth / (2 * half);
      net.moveTo({ position: { x: 0, y: bands[0].top - 20 + (canvasBox.clientHeight / 2) / scale }, scale: scale, animation: anim });
    } else {
      realFit(animate ? { animation: anim } : undefined);
    }
    fitWidth = el.clientWidth;
  }

  function setFull(on) {
    state.full = on;
    if (stage) stage.classList.toggle("is-full", on);
    document.body.classList.toggle("graph-full-open", on);
    syncControls();
    // let the new layout settle before measuring
    setTimeout(function () { resize(); fitView(false); }, 30);
  }

  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && state.full) setFull(false);
  });

  // Recompute the canvas only when the width changes (rotation, desktop resize) or in full
  // screen. A height-only change is the phone address bar, and following it would make the
  // page jump while the reader scrolls.
  var layoutWidth = el.clientWidth, resizeTimer = null;
  window.addEventListener("resize", function () {
    clearTimeout(resizeTimer);
    resizeTimer = setTimeout(function () {
      var widthChanged = el.clientWidth !== layoutWidth;
      layoutWidth = el.clientWidth;
      if (widthChanged && state.view === "layers") layerLayout();
      if (widthChanged || state.full) resize();
      if (widthChanged) fitView(false);
    }, 150);
  });

  // layered view ----------------------------------------------------------------
  // Each layer is a band; its statutes wrap into rows sorted by lead topic, then year.
  var LAYER_NAMES = { 0: "Constitution", 1: "Framework statutes", 2: "Specific authorizations", 3: "Targeted provisions", 4: "Executive orders", 5: "U.S. Code titles", 6: "Supreme Court cases" };
  var TOPIC_ORDER = ["foundations", "organization", "use-of-force", "purse", "emergencies", "intelligence",
    "military-at-home", "diplomacy-aid", "arms-technology", "economic-security", "civilian-harm"];
  var COL_W = 250, ROW_H = 100, BAND_GAP = 170;
  // fewer, taller columns on a phone so the labels stay readable at full width
  function cols() { return isPhone() ? 3 : 7; }
  var savedPositions = null, bands = [];

  function layerLayout() {
    var hide = hideHistoric();
    var COLS = cols();
    var byLevel = {};
    Object.keys(base).forEach(function (id) {
      var n = base[id];
      if (isHidden(n)) return;
      (byLevel[n.level] = byLevel[n.level] || []).push(n);
    });
    var y = 0, updates = [];
    bands = [];
    Object.keys(byLevel).sort().forEach(function (lvl) {
      var list = byLevel[lvl].sort(function (a, b) {
        return (TOPIC_ORDER.indexOf(a.topic) - TOPIC_ORDER.indexOf(b.topic)) || (a.year - b.year);
      });
      var rows = Math.ceil(list.length / COLS);
      bands.push({ level: +lvl, top: y - ROW_H / 2 - 40, bottom: y + (rows - 1) * ROW_H + ROW_H / 2 });
      list.forEach(function (n, i) {
        var inRow = Math.min(COLS, list.length - Math.floor(i / COLS) * COLS);
        updates.push({ id: n.id, x: ((i % COLS) - (inRow - 1) / 2) * COL_W, y: y + Math.floor(i / COLS) * ROW_H });
      });
      y += rows * ROW_H + BAND_GAP;
    });
    nodesDS.update(updates);
  }

  function setView(v) {
    if (v === state.view) return;
    state.view = v;
    if (v === "layers") {
      savedPositions = net.getPositions();
      net.setOptions({ physics: { enabled: false }, edges: { smooth: { type: "cubicBezier", forceDirection: "vertical", roundness: 0.35 } } });
      layerLayout();
    } else {
      net.setOptions({ edges: { smooth: { type: "continuous" } } });
      // back to the saved layout; physics stays off so nothing drifts
      if (savedPositions) {
        nodesDS.update(Object.keys(savedPositions).map(function (id) {
          return { id: id, x: savedPositions[id].x, y: savedPositions[id].y };
        }));
      }
    }
    resize();
    apply();
    net.redraw();
    // fit once the resized canvas has been drawn
    setTimeout(function () { fitView(false); }, 60);
  }

  // shade and label each band in the layered view
  net.on("beforeDrawing", function (ctx) {
    if (state.view !== "layers") return;
    var half = (cols() * COL_W) / 2 + 60;
    ctx.save();
    bands.forEach(function (b, i) {
      ctx.fillStyle = i % 2 ? "#f4f6f9" : "#eaeef3";
      ctx.fillRect(-half, b.top, 2 * half, b.bottom - b.top);
      ctx.font = "700 28px Segoe UI, Helvetica Neue, Arial, sans-serif";
      ctx.fillStyle = "#1b2a41";
      ctx.textAlign = "left";
      ctx.fillText(LAYER_NAMES[b.level], -half + 16, b.top + 32);
    });
    ctx.restore();
  });

  // the connections table -----------------------------------------------------------
  function tableEl() { return window.jQuery && window.jQuery("#conn-table table.dataTable"); }

  if (window.jQuery && window.jQuery.fn.dataTable) {
    window.jQuery.fn.dataTable.ext.search.push(function (settings, data) {
      if (!settings.nTable.closest || !settings.nTable.closest("#conn-table")) return true;
      var f = base[data[4]], t = base[data[5]];
      if (!f || !t) return true;
      if (isHidden(f) || isHidden(t)) return false;
      if (state.picked.length) return isPicked(data[4]) || isPicked(data[5]);
      if (focusActive()) return matches(f) || matches(t);
      return true;
    });
  }

  function drawTable() {
    var t = tableEl();
    if (!t || !t.length) return;
    var api = t.DataTable();
    api.draw();
    var label = document.getElementById("conn-status");
    if (!label) return;
    var shown = api.page.info().recordsDisplay, total = api.page.info().recordsTotal;
    var names = state.picked.map(function (id) { return base[id].label; });
    var what = names.length > 3 ? "connections of " + names.length + " picked laws"
             : names.length ? "connections of " + names.join(names.length > 2 ? ", " : " and ").replace(/, ([^,]*)$/, ", and $1")
             : focusActive() ? "connections touching the focused statutes" : "all connections";
    label.innerHTML = "Showing " + shown + " of " + total + " (" + what + ")" +
      (names.length || focusActive() ? " <button type=\"button\" class=\"link-button\" id=\"conn-clear\">Show all</button>" : "");
    var clear = document.getElementById("conn-clear");
    if (clear) clear.addEventListener("click", function () { root.querySelector("#graph-reset").click(); });
  }

  // the table may initialize after the graph
  if (window.jQuery) window.jQuery(document).on("init.dt", function () { drawTable(); });

  document.addEventListener("wiki:historic", function () {
    dropHidden();
    apply();
    if (state.view === "layers") { layerLayout(); fitView(true); }
  });

  // links can preset the view: ?focus=<id>, ?topic=<key>[,<key>], ?title=<n>, ?layer=<key>, ?view=layers.
  // Links made before topics replaced domains (D-026) still open the nearest topic.
  var params = new URLSearchParams(window.location.search);
  var LEGACY = { "war-powers": "use-of-force", "intelligence": "intelligence", "aid-sanctions": "diplomacy-aid",
    "defense-arms": "organization", "foreign-policy": "diplomacy-aid", "civilian-protection": "civilian-harm",
    "purse": "purse", "foundations": "foundations" };
  var wanted = params.get("topic") ? params.get("topic").split(",")
    : params.get("domain") ? params.get("domain").split(",").map(function (d) { return LEGACY[d]; }) : [];
  state.topics = wanted.filter(function (d, i) {
    return d && wanted.indexOf(d) === i && TOPIC_ORDER.indexOf(d) >= 0;
  });
  if (params.get("title")) state.title = params.get("title");
  if (params.get("layer")) state.layer = params.get("layer");
  // phones get a shorter canvas than the 760px desktop default
  resize();
  net.once("stabilizationIterationsDone", function () {
    // the layout is computed once, then held still: only the reader moves nodes or the view
    net.setOptions({ physics: { enabled: false } });
    var focus = params.get("focus");
    if (params.get("view") === "layers") setView("layers");
    else fitView(false);
    if (focus && base[focus]) select(focus, true); else apply();
  });
  apply();
}
