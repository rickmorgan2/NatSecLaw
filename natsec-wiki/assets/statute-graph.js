// A statute's own knowledge graph, below "Connections" on each statute page.
// R/build_pages.R writes the law, every law and court case linked to it, and the links
// among them into <script id="statute-graph-data">; this script draws them with the
// vis-network library in assets/vis/. The layout is computed once and then held still:
// only the reader moves nodes or the view.
(function () {
  function init() {
    var holder = document.querySelector(".statute-graph");
    var dataEl = document.getElementById("statute-graph-data");
    if (!holder || !dataEl || !window.vis) return;
    var data = JSON.parse(dataEl.textContent);

    // vis-network shows a string title as plain text; an element keeps the markup
    function tip(html) { var d = document.createElement("div"); d.innerHTML = html; return d; }
    function esc(s) { var d = document.createElement("div"); d.textContent = s; return d.innerHTML; }
    var nodes = new vis.DataSet(data.nodes.map(function (n) {
      var node = {
        id: n.id, label: n.label, shape: n.shape, size: n.size, title: tip(n.title),
        color: { background: n.color, border: n.focal ? "#1b2a41" : n.color,
                 highlight: { background: n.color, border: "#1b2a41" }, hover: { background: n.color, border: "#1b2a41" } },
        borderWidth: n.focal ? 3 : 1
      };
      // the page's own law is larger, with a dark border and a larger label
      if (n.focal) node.font = { size: 19 };
      return node;
    }));
    var edges = new vis.DataSet(data.edges.map(function (e, i) {
      return { id: "e" + i, from: e.from, to: e.to, arrows: e.arrows, dashes: e.dashes,
               color: { color: e.color, highlight: e.color, hover: e.color }, title: tip(e.title), text: e.title };
    }));

    var net = new vis.Network(holder, { nodes: nodes, edges: edges }, {
      nodes: { font: { size: 16, color: "#1b2a41", strokeWidth: 4, strokeColor: "#ffffff" } },
      edges: { width: 2.4, smooth: { type: "continuous" } },
      physics: { solver: "forceAtlas2Based", forceAtlas2Based: { gravitationalConstant: -120, springLength: 130 },
                 stabilization: { iterations: 300 } },
      layout: { randomSeed: 7 },
      interaction: { tooltipDelay: 120, hover: true }
    });
    if (window.wikiGraphLines) window.wikiGraphLines(net);
    net.once("stabilizationIterationsDone", function () {
      net.setOptions({ physics: { enabled: false } });
      net.fit();
    });

    // a line under the graph names what was selected, with a link to its page
    var byId = {};
    data.nodes.forEach(function (n) { byId[n.id] = n; });
    var pick = holder.parentNode.querySelector(".graph-pick");
    var hint = pick ? pick.innerHTML : "";
    net.on("click", function (p) {
      if (!pick) return;
      if (p.nodes.length) {
        var n = byId[p.nodes[0]];
        pick.innerHTML = "<strong>" + esc(n.label) + "</strong>" +
          (n.focal ? " · this page" : " · <a href=\"" + n.url + "\">Open its page</a>");
      } else if (p.edges.length) {
        pick.innerHTML = edges.get(p.edges[0]).text.replace(/<br\s*\/?>/i, ": ");
      } else {
        pick.innerHTML = hint;
      }
    });
    net.on("doubleClick", function (p) {
      var n = p.nodes.length && byId[p.nodes[0]];
      if (n && !n.focal) window.location.href = n.url;
    });

    // the site-wide "Current law only" switch hides repealed and superseded laws,
    // except the law this page is about
    function hideHistoric() {
      var hide = window.wikiHideHistoric ? window.wikiHideHistoric() : false;
      nodes.update(data.nodes.filter(function (n) { return n.historic && !n.focal; })
        .map(function (n) { return { id: n.id, hidden: hide }; }));
    }
    document.addEventListener("wiki:historic", hideHistoric);
    hideHistoric();
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
