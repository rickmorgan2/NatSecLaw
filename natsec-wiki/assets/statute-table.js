// Statute list (statutes/index.html): filters, column sorting, and a shareable URL.
// R/build_pages.R inlines this file into the generated page. Each row carries
// data-topics (" use-of-force intelligence ", lead first), data-reading ("core" for a law on a
// study unit's core reading path, else "other"), data-layer, data-status,
// data-titles (" 10 50 "), data-year, data-name, rank attributes for sorting, and
// data-tags for search. A law matches a topic filter under any of its topics. The
// site-wide switch in _includes/site.html hides rows marked .historic-row; this script
// only counts them.
(function () {
  var table = document.querySelector(".statute-table");
  if (!table) return;
  var tbody = table.tBodies[0];
  var rows = Array.prototype.slice.call(tbody.rows);
  var q = document.getElementById("sf-q");
  var sel = {
    reading: document.getElementById("sf-reading"),
    topic: document.getElementById("sf-topic"),
    layer: document.getElementById("sf-layer"),
    status: document.getElementById("sf-status"),
    title: document.getElementById("sf-title")
  };
  var count = document.getElementById("sf-count");
  var empty = document.getElementById("sf-empty");
  var sortKey = "year", sortDir = 1;
  // links made before topics replaced domains (D-026) still open the nearest topic
  var LEGACY = { "war-powers": "use-of-force", "intelligence": "intelligence", "aid-sanctions": "diplomacy-aid",
    "defense-arms": "organization", "foreign-policy": "diplomacy-aid", "civilian-protection": "civilian-harm",
    "purse": "purse", "foundations": "foundations" };

  var sortValue = {
    name: function (tr) { return tr.getAttribute("data-name"); },
    year: function (tr) { return +tr.getAttribute("data-year"); },
    topic: function (tr) { return +tr.getAttribute("data-topic-rank"); },
    layer: function (tr) { return +tr.getAttribute("data-layer-rank"); },
    status: function (tr) { return +tr.getAttribute("data-status-rank"); }
  };

  function matches(tr, words) {
    for (var k in sel) {
      var v = sel[k].value;
      if (!v) continue;
      // topics and code titles are space-padded lists; layer and status hold one value
      if (k === "title" || k === "topic") {
        if (tr.getAttribute("data-" + k + "s").indexOf(" " + v + " ") < 0) return false;
      } else if (tr.getAttribute("data-" + k) !== v) return false;
    }
    if (!words.length) return true;
    var text = (tr.textContent + " " + tr.getAttribute("data-tags") + " " + tr.getAttribute("data-statute")).toLowerCase();
    return words.every(function (w) { return text.indexOf(w) >= 0; });
  }

  // rows shown after the filters and the current-law switch
  function update() {
    var words = q.value.toLowerCase().split(/\s+/).filter(Boolean);
    var hideHistoric = document.body.classList.contains("hide-historic");
    var shown = 0;
    rows.forEach(function (tr) {
      tr.hidden = !matches(tr, words);
      if (!tr.hidden && !(hideHistoric && tr.classList.contains("historic-row"))) shown++;
    });
    count.textContent = shown === rows.length ? "Showing all " + rows.length + " entries."
      : "Showing " + shown + " of " + rows.length + " entries.";
    empty.hidden = shown > 0;
  }

  // keep the filters in the address bar, so a filtered list can be bookmarked or sent
  function save() {
    var p = new URLSearchParams();
    if (q.value.trim()) p.set("q", q.value.trim());
    for (var k in sel) if (sel[k].value) p.set(k, sel[k].value);
    var s = p.toString();
    try {
      window.history.replaceState(null, "", window.location.pathname + (s ? "?" + s : "") + window.location.hash);
    } catch (e) { /* some browsers refuse this on file:// pages */ }
  }

  function load() {
    var p = new URLSearchParams(window.location.search);
    q.value = p.get("q") || "";
    for (var k in sel) {
      var v = p.get(k) || (k === "topic" ? LEGACY[p.get("domain")] : null);
      var known = v && Array.prototype.some.call(sel[k].options, function (o) { return o.value === v; });
      sel[k].value = known ? v : "";
    }
  }

  function sort() {
    var get = sortValue[sortKey];
    rows.sort(function (a, b) {
      var x = get(a), y = get(b);
      var c = x < y ? -1 : x > y ? 1 : 0;
      return (c || (+a.getAttribute("data-year") - +b.getAttribute("data-year"))) * sortDir;
    });
    rows.forEach(function (tr) { tbody.appendChild(tr); });
    table.querySelectorAll("th[data-sort]").forEach(function (th) {
      th.setAttribute("aria-sort", th.getAttribute("data-sort") !== sortKey ? "none" : sortDir > 0 ? "ascending" : "descending");
    });
  }

  table.querySelectorAll("th[data-sort] button").forEach(function (btn) {
    btn.addEventListener("click", function () {
      var key = btn.parentNode.getAttribute("data-sort");
      sortDir = key === sortKey ? -sortDir : 1;
      sortKey = key;
      sort();
    });
  });

  q.addEventListener("input", function () { update(); save(); });
  for (var k in sel) sel[k].addEventListener("change", function () { update(); save(); });
  document.getElementById("sf-reset").addEventListener("click", function () {
    q.value = "";
    for (var k in sel) sel[k].value = "";
    update();
    save();
  });
  // the site-wide switch marks and hides rows after this script loads
  document.addEventListener("wiki:historic", update);

  load();
  sort();
  update();
})();
