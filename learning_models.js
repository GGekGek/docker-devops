(function () {
  "use strict";

  // All models are deterministic teaching diagrams. They do not contact Docker.
  var serial = 0;
  var instances = new WeakMap();

  function escapeText(value) {
    return String(value).replace(/[&<>"']/g, function (character) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[character];
    });
  }

  function worldContext(options) {
    var supplied = options && options.context;
    if (typeof supplied === "function") supplied = supplied();
    supplied = supplied || {};
    var experience = window.CourseExperience || {};
    var world = typeof experience.getWorld === "function" ? experience.getWorld() : supplied.world;
    var execution = typeof experience.getExecution === "function" ? experience.getExecution() : supplied.execution;
    if (!world) world = "laptop";
    if (!execution) execution = world === "remote" ? "remote" : "laptop";
    return { world: world, execution: execution, mode: supplied.mode || supplied.courseContext || "release" };
  }

  function button(action, label, pressed, disabled) {
    return '<button type="button" data-cm-action="' + escapeText(action) + '"' +
      (pressed === null ? "" : ' aria-pressed="' + Boolean(pressed) + '"') +
      (disabled ? " disabled" : "") + ">" + escapeText(label) + "</button>";
  }

  function controlGroup(label, buttons) {
    return '<div class="cm-control-group" role="group" aria-label="' + escapeText(label) + '">' + buttons.join("") + "</div>";
  }

  function node(x, y, w, h, title, sub, tone, selected) {
    return '<g class="cm-node ' + escapeText(tone || "") + (selected ? " is-selected" : "") + '">' +
      '<rect x="' + x + '" y="' + y + '" width="' + w + '" height="' + h + '" rx="14"/>' +
      '<text class="cm-node-title" x="' + (x + 16) + '" y="' + (y + 27) + '">' + escapeText(title) + "</text>" +
      (sub ? '<text class="cm-node-sub" x="' + (x + 16) + '" y="' + (y + 48) + '">' + escapeText(sub) + "</text>" : "") +
      "</g>";
  }

  function wire(x1, y1, x2, y2, label, tone) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    var length = Math.sqrt(dx * dx + dy * dy) || 1;
    var ax = x2 - dx / length * 12;
    var ay = y2 - dy / length * 12;
    var px = -dy / length * 5;
    var py = dx / length * 5;
    return '<g class="cm-wire ' + escapeText(tone || "") + '">' +
      '<path d="M' + x1 + " " + y1 + " L" + x2 + " " + y2 + '"/>' +
      '<path d="M' + (ax + px) + " " + (ay + py) + " L" + x2 + " " + y2 + " L" + (ax - px) + " " + (ay - py) + '"/>' +
      (label ? '<text x="' + ((x1 + x2) / 2) + '" y="' + ((y1 + y2) / 2 - 12) + '">' + escapeText(label) + "</text>" : "") +
      "</g>";
  }

  function stage(id, title, description, drawing, lane) {
    return '<div class="cm-stage"><div class="cm-scroll" tabindex="0" role="region" aria-label="Scroll diagram horizontally if needed">' +
      '<svg viewBox="0 0 760 290" role="img" aria-labelledby="' + id + '-title ' + id + '-desc">' +
      '<title id="' + id + '-title">' + escapeText(title) + '</title><desc id="' + id + '-desc">' + escapeText(description) + "</desc>" +
      '<rect class="cm-stage-ground" x="1" y="1" width="758" height="288" rx="18"/>' +
      (lane || "") + drawing + '</svg></div><p class="cm-scroll-hint">Scroll the diagram sideways if needed →</p></div>';
  }

  function shell(id, title, subtitle, stageHtml, controls, result, note) {
    return '<section class="course-model" aria-label="' + escapeText(title) + '">' +
      '<div class="cm-heading"><div><span class="cm-eyebrow">TOUCH THE CONCEPT · SIMULATION</span><h3>' + escapeText(title) + '</h3></div>' +
      '<span class="cm-concept-badge">Conceptual model</span></div>' +
      '<p class="cm-subtitle">' + escapeText(subtitle) + '</p>' + stageHtml +
      '<div class="cm-controls">' + controls + "</div>" +
      '<p class="cm-result" role="status" aria-live="polite">' + escapeText(result) + "</p>" +
      '<p class="cm-note">' + escapeText(note) + "</p></section>";
  }

  var models = {
    imageLifecycle: {
      initial: function () { return { a: "absent", b: "absent", message: "Select Run A, then Run B. One image can create separate containers." }; },
      reduce: function (state, action) {
        var next = Object.assign({}, state);
        if (action === "reset") return this.initial();
        if (action === "spawn-a" && state.a === "absent") { next.a = "running"; next.message = "Container A is running from the image. The image remains available."; }
        if (action === "spawn-b" && state.b === "absent") { next.b = "running"; next.message = "Container B is a separate instance of the same image."; }
        if (action === "stop-a" && state.a === "running") { next.a = "stopped"; next.message = "A stopped: its main process exited. B and the image did not change."; }
        if (action === "start-a" && state.a === "stopped") { next.a = "running"; next.message = "A started again as the same container instance. This is not a clean recreation."; }
        if (action === "remove-a" && state.a === "stopped") { next.a = "absent"; next.message = "A and its writable layer were removed. B and the image remain."; }
        return next;
      },
      view: function (state, context, id) {
        var drawing = wire(256, 144, 430, 95, "run A", state.a === "absent" ? "muted" : "good") +
          wire(256, 162, 430, 208, "run B", state.b === "absent" ? "muted" : "good") +
          node(52, 112, 204, 72, "PINNED IMAGE", "packaged definition", "blue", true) +
          node(430, 52, 266, 76, "CONTAINER A", state.a === "absent" ? "not created" : state.a, state.a === "running" ? "green" : "neutral", state.a !== "absent") +
          node(430, 172, 266, 76, "CONTAINER B", state.b === "absent" ? "not created" : state.b, state.b === "running" ? "green" : "neutral", state.b !== "absent");
        var controls = controlGroup("Container actions", [
          button("spawn-a", "Run A from image", null, state.a !== "absent"),
          button("spawn-b", "Run B from image", null, state.b !== "absent"),
          button("stop-a", "Stop A", null, state.a !== "running"),
          button("start-a", "Start A", null, state.a !== "stopped"),
          button("remove-a", "Remove A", null, state.a !== "stopped"),
          button("reset", "Reset model", null, false)
        ]);
        return shell(id, "One image, two container lifetimes", "Predict what changes when A stops or disappears.", stage(id, "Image and two separate containers", "A and B can run from one image. Removing A leaves B and the image.", drawing), controls, state.message,
          "Docker run also creates runtime configuration and a writable layer. Real state needs inspection; this page executes no Docker command.");
      }
    },
    networkPath: {
      initial: function () { return { caller: "laptop", tunnel: false, message: "Choose a caller. The meaning of localhost follows the caller." }; },
      reduce: function (state, action) {
        if (action === "reset") return this.initial();
        var next = Object.assign({}, state);
        if (action.indexOf("caller-") === 0) next.caller = action.slice(7);
        if (action === "tunnel") next.tunnel = !state.tunnel;
        return next;
      },
      view: function (state, context, id) {
        var remote = context.execution === "remote";
        var origin = state.caller;
        var reachable = origin === "host" || (origin === "laptop" && (!remote || state.tunnel));
        var text = origin === "api"
          ? "Inside the API, 127.0.0.1 refers to the API container itself. It does not name the host publication or PostgreSQL."
          : origin === "host"
            ? (remote ? "In the SSH shell, 127.0.0.1 is the remote server. Its loopback publication is reachable there." : "On My Laptop, the host shell and browser use the laptop host loopback publication.")
            : remote
              ? (state.tunnel ? "The laptop browser reaches its own tunnel endpoint; SSH forwards to the server loopback publication. No public API port is needed." : "The remote server 127.0.0.1 is not directly reachable from the laptop browser. Open the SSH tunnel first.")
              : "The laptop browser reaches the local host loopback publication directly. SSH is not part of this route.";
        var lineTone = reachable ? "good" : "bad";
        var drawing = wire(214, 145, 303, 145, remote ? "SSH tunnel" : "local", origin === "laptop" ? lineTone : "muted") +
          wire(493, 145, 555, 145, "port", origin === "api" ? "muted" : "good") +
          node(26, 105, 188, 80, "LAPTOP", "browser localhost", "neutral", origin === "laptop") +
          node(303, 105, 190, 80, remote ? "REMOTE HOST" : "DOCKER HOST", "127.0.0.1:8080", "blue", origin === "host") +
          node(555, 105, 176, 80, "API CONTAINER", "own localhost", "green", origin === "api") +
          '<text class="cm-stage-note" x="35" y="245">127.0.0.1 always means the current network namespace.</text>';
        var controls = controlGroup("Choose request origin", [
          button("caller-laptop", "Laptop browser", origin === "laptop", false),
          button("caller-host", remote ? "Remote shell" : "Host shell", origin === "host", false),
          button("caller-api", "Inside API", origin === "api", false)
        ]) + controlGroup("Remote access", [
          button("tunnel", state.tunnel ? "SSH tunnel on" : "SSH tunnel off", state.tunnel, !remote),
          button("reset", "Reset model", null, false)
        ]);
        return shell(id, "Where does localhost lead?", remote ? "My Own Cloud: your browser and Docker Engine are on different machines." : "My Laptop: your browser and Docker Engine share a local host route.",
          stage(id, "Caller relative localhost and port route", text, drawing), controls, text,
          "This model assumes the intended service is running and the host port is bound to loopback. A tunnel forwards a route; it does not publish the API to the Internet.");
      }
    },
    privateDns: {
      initial: function () { return { probe: "api-pg" }; },
      reduce: function (state, action) { return action === "reset" ? this.initial() : { probe: action }; },
      view: function (state, context, id) {
        var descriptions = {
          "api-pg": "API → postgres:5432 succeeds in this model: both services share the private data network. Real DNS, process readiness, credentials and port still need testing.",
          "proxy-api": "Proxy → delivery-api:8000 succeeds in this model: they share the edge network.",
          "api-local": "API → localhost:5432 stays inside the API container. PostgreSQL is a different container.",
          "browser-pg": "Browser → postgres:5432 has no route. Docker service DNS is private and PostgreSQL has no host publication.",
          "proxy-pg": "Proxy → postgres:5432 has no direct route in the intended topology: the proxy does not join the private data network."
        };
        var probe = state.probe;
        var edge = probe === "proxy-api";
        var data = probe === "api-pg";
        var drawing = '<rect class="cm-lane edge" x="188" y="43" width="344" height="92" rx="16"/><text class="cm-lane-label" x="207" y="65">EDGE NETWORK</text>' +
          '<rect class="cm-lane data" x="384" y="145" width="354" height="97" rx="16"/><text class="cm-lane-label" x="405" y="168">PRIVATE DATA NETWORK</text>' +
          wire(169, 118, 203, 118, "", "muted") +
          wire(362, 118, 402, 118, "service DNS", edge ? "good" : "muted") +
          wire(528, 170, 580, 193, "postgres:5432", data ? "good" : "muted") +
          node(20, 86, 149, 70, "BROWSER", "off network", "neutral", probe === "browser-pg") +
          node(203, 86, 159, 70, "PROXY", "edge only", "blue", probe === "proxy-api" || probe === "proxy-pg") +
          node(402, 86, 126, 70, "API", "edge + data", "blue", probe === "api-pg" || probe === "api-local") +
          node(580, 176, 145, 65, "POSTGRES", "data only", "green", probe === "api-pg");
        var controls = controlGroup("Probe a path", [
          button("api-pg", "API → postgres", probe === "api-pg", false),
          button("proxy-api", "Proxy → API", probe === "proxy-api", false),
          button("api-local", "API → localhost:5432", probe === "api-local", false),
          button("browser-pg", "Browser → postgres", probe === "browser-pg", false),
          button("proxy-pg", "Proxy → postgres", probe === "proxy-pg", false),
          button("reset", "Reset model", null, false)
        ]);
        return shell(id, "Who can name PostgreSQL?", "Select a caller before judging whether a service name resolves and a path exists.",
          stage(id, "Proxy API PostgreSQL edge and data networks", descriptions[probe], drawing), controls, descriptions[probe],
          "TD3 isolates API and PostgreSQL. TD4 adds the proxy and separate edge network. No API or database host port is published in the complete stack.");
      }
    },
    persistence: {
      initial: function () { return { layer: 0, volume: 0, backup: null, message: "Write one model record, then compare container replacement with volume loss." }; },
      reduce: function (state, action) {
        if (action === "reset") return this.initial();
        var next = Object.assign({}, state);
        if (action === "write") {
          next.layer += 1;
          next.volume += 1;
          next.message = "The model writes comparable sample records in both stores. These are illustrative copies, not the course database layout.";
        }
        if (action === "replace") {
          next.layer = 0;
          next.message = "Replacing the container removes its old writable layer; the independent named volume can be reattached.";
        }
        if (action === "backup") {
          next.backup = state.volume;
          next.message = "A separate model backup now holds " + next.backup + " record(s). A real pg_dump and restore test require their own evidence.";
        }
        if (action === "lose") {
          next.volume = 0;
          next.message = "The model volume is gone. Container replacement cannot recover it. A prior separate backup may.";
        }
        if (action === "restore" && state.backup !== null) {
          next.volume = state.backup;
          next.message = "The model restored " + next.volume + " record(s) from its earlier backup. Newer writes would be absent.";
        }
        return next;
      },
      view: function (state, context, id) {
        var backup = state.backup === null ? "none" : state.backup + " record(s)";
        var drawing = wire(233, 142, 298, 142, "writes", state.layer ? "good" : "muted") +
          wire(233, 178, 516, 178, "persists", state.volume ? "good" : "muted") +
          node(26, 107, 207, 94, "CONTAINER", "replaceable process", "blue", true) +
          node(298, 94, 187, 82, "WRITABLE LAYER", state.layer + " model record(s)", state.layer ? "green" : "neutral", Boolean(state.layer)) +
          node(516, 94, 215, 82, "NAMED VOLUME", state.volume + " model record(s)", state.volume ? "green" : "neutral", Boolean(state.volume)) +
          node(516, 202, 215, 60, "SEPARATE BACKUP", backup, state.backup === null ? "neutral" : "blue", state.backup !== null);
        var controls = controlGroup("Change storage lifetime", [
          button("write", "Write record", null, false),
          button("replace", "Replace container", null, false),
          button("backup", "Save model backup", null, false),
          button("lose", "Lose model volume", null, false),
          button("restore", "Restore backup", null, state.backup === null),
          button("reset", "Reset model", null, false)
        ]);
        return shell(id, "What survives replacement?", "A container layer, named volume and backup have different lifetimes.",
          stage(id, "Container layer volume and backup lifetimes", "Layer " + state.layer + ", volume " + state.volume + ", separate backup " + backup + ".", drawing),
          controls, state.message, "This toy model stores nothing outside the page. Volume persistence is not a backup or proof of recoverability; a real clean restore must be tested.");
      }
    },
    requestTrace: {
      initial: function () { return { fault: "healthy", sent: false, inspected: false }; },
      reduce: function (state, action) {
        if (action === "reset") return this.initial();
        if (action === "repair" && state.inspected) return { fault: "healthy", sent: true, inspected: false };
        if (action === "send") return { fault: state.fault, sent: true, inspected: false };
        if (action === "inspect") return { fault: state.fault, sent: state.sent, inspected: true };
        if (action.indexOf("fault-") === 0) return { fault: action.slice(6), sent: false, inspected: false };
        return state;
      },
      view: function (state, context, id) {
        var remote = context.execution === "remote";
        var fault = state.fault;
        if (fault === "no-tunnel" && !remote) fault = "healthy";
        var outcomes = {
          healthy: "The request reaches the proxy and API. /healthz and /readyz return 200 in this model.",
          upstream: "The proxy is reachable, but its API upstream is unavailable. This seeded proxy-to-API fault can yield HTTP 502.",
          database: "The proxy and API remain reachable. /healthz can return 200; the supplied API /readyz returns HTTP 503 when PostgreSQL is unavailable.",
          "no-tunnel": "The remote host publishes only on loopback, and no tunnel exists. The laptop cannot reach the proxy; there is no HTTP status to call 502."
        };
        var tests = {
          healthy: "Inspect the active proxy route and confirm the same /healthz, /readyz and application request after any repair.",
          upstream: "Check the proxy upstream target and its error log; then probe delivery-api:8000 from the edge network. Do not change PostgreSQL before locating the failed hop.",
          database: "Compare /healthz with /readyz; inspect PostgreSQL state and logs, then test API → postgres:5432 on the data network.",
          "no-tunnel": "From the remote shell, probe 127.0.0.1:8080; on the laptop, check the SSH tunnel. Do not publish the proxy on all interfaces to make the browser pass."
        };
        var message = !state.sent ? "Choose a seeded fault, then send one request." : outcomes[fault];
        if (state.inspected && state.sent) message += " Next discriminating test: " + tests[fault];
        var badEntry = fault === "no-tunnel" && state.sent;
        var badProxy = fault === "upstream" && state.sent;
        var badData = fault === "database" && state.sent;
        var drawing = '<rect class="cm-lane edge" x="150" y="46" width="460" height="98" rx="16"/><text class="cm-lane-label" x="172" y="67">EDGE REQUEST PATH</text>' +
          '<rect class="cm-lane data" x="388" y="169" width="350" height="84" rx="16"/><text class="cm-lane-label" x="409" y="190">PRIVATE DATA PATH</text>' +
          wire(166, 120, 216, 120, remote ? "tunnel" : "local", badEntry ? "bad" : state.sent ? "good" : "muted") +
          wire(365, 120, 425, 120, "upstream", badProxy ? "bad" : state.sent && !badEntry ? "good" : "muted") +
          wire(570, 148, 615, 204, "dependency", badData ? "bad" : state.sent && !badEntry && !badProxy ? "good" : "muted") +
          node(20, 86, 146, 76, "BROWSER", remote ? "laptop" : "local", "neutral", true) +
          node(216, 86, 149, 76, "PROXY", "127.0.0.1:8080", badEntry ? "neutral" : "blue", true) +
          node(425, 86, 145, 76, "API", "/readyz", badProxy ? "neutral" : "blue", true) +
          node(615, 198, 119, 58, "POSTGRES", "private", badData ? "red" : "green", true);
        var scenarios = [
          button("fault-healthy", "Healthy", fault === "healthy", false),
          button("fault-upstream", "Proxy → API broken", fault === "upstream", false),
          button("fault-database", "PostgreSQL stopped", fault === "database", false)
        ];
        if (remote) scenarios.push(button("fault-no-tunnel", "No SSH tunnel", fault === "no-tunnel", false));
        var controls = controlGroup("Seed one condition", scenarios) +
          controlGroup("Trace and repair", [
            button("send", "Send request", null, false),
            button("inspect", "Inspect failed hop", null, !state.sent),
            button("repair", "Repair and replay", null, !state.sent || !state.inspected || fault === "healthy"),
            button("reset", "Reset model", null, false)
          ]);
        return shell(id, "Follow one request before repair", "Watch where the request stops; choose a test that identifies that hop.",
          stage(id, "Browser proxy API PostgreSQL request path", outcomes[fault], drawing), controls, message,
          "The guided TD4 fault stops PostgreSQL and checks readiness; it is distinct from a proxy upstream 502. These are seeded illustrations, not measured HTTP responses.");
      }
    },
    privilegeBoundary: {
      initial: function () {
        return { nonRoot: true, readOnly: true, capDrop: true, socketMount: false, socketAccess: false, tested: false };
      },
      reduce: function (state, action) {
        if (action === "reset") return this.initial();
        var next = Object.assign({}, state);
        if (action === "test") next.tested = true;
        if (action === "uid") next.nonRoot = !state.nonRoot;
        if (action === "readonly") next.readOnly = !state.readOnly;
        if (action === "caps") next.capDrop = !state.capDrop;
        if (action === "socket") {
          next.socketMount = !state.socketMount;
          if (!next.socketMount) next.socketAccess = false;
        }
        if (action === "access" && state.socketMount) next.socketAccess = !state.socketAccess;
        return next;
      },
      view: function (state, context, id) {
        var hostAuthority = state.socketMount && state.socketAccess;
        var rootWrite = state.readOnly ? "Denied by read-only root filesystem" : "Allowed on a path writable by this UID";
        var message = state.tested
          ? "Allowed: API response, approved /tmp write and secret-file read in this model. Root-path probe: " + rootWrite + ". " +
            (hostAuthority ? "The accessible Docker socket creates a path to daemon and host authority." : "No accessible Docker socket path is modeled.")
          : "Toggle one control, then run both an allowed and a forbidden probe.";
        var drawing = '<rect class="cm-lane edge" x="30" y="34" width="459" height="222" rx="16"/><text class="cm-lane-label" x="49" y="56">APPLICATION BOUNDARY</text>' +
          wire(233, 139, 314, 101, "allowed", "good") +
          wire(233, 167, 314, 213, state.readOnly ? "blocked" : "good", state.readOnly ? "bad" : "good") +
          wire(489, 149, 556, 149, "socket", hostAuthority ? "bad" : "muted") +
          node(52, 105, 181, 83, "API PROCESS", state.nonRoot ? "UID 10001" : "UID 0", "blue", true) +
          node(314, 62, 169, 74, "/tmp + SECRET", "approved access", "green", true) +
          node(314, 178, 169, 74, "ROOT PATH", state.readOnly ? "read-only" : "writable", state.readOnly ? "neutral" : "red", true) +
          node(556, 105, 180, 83, "DOCKER DAEMON", hostAuthority ? "host authority path" : "no access modeled", hostAuthority ? "red" : "neutral", hostAuthority);
        var controls = controlGroup("Application controls", [
          button("uid", state.nonRoot ? "Non-root API on" : "Non-root API off", state.nonRoot, false),
          button("readonly", state.readOnly ? "Read-only root on" : "Read-only root off", state.readOnly, false),
          button("caps", state.capDrop ? "Capabilities dropped" : "Capabilities retained", state.capDrop, false)
        ]) + controlGroup("Daemon boundary", [
          button("socket", state.socketMount ? "Socket mounted" : "Socket absent", state.socketMount, false),
          button("access", state.socketAccess ? "Socket accessible" : "Socket inaccessible", state.socketAccess, !state.socketMount)
        ]) + controlGroup("Observe", [
          button("test", "Run allowed + denied probes", null, false),
          button("reset", "Reset model", null, false)
        ]);
        return shell(id, "Does least privilege preserve the job?", "Change one control while tracing an allowed action and an abuse path.",
          stage(id, "API runtime boundary and Docker daemon authority", message, drawing), controls, message,
          "A failed write to /etc by a non-root UID is not evidence of a read-only filesystem. The modeled root-path probe uses a path that UID could otherwise write. Socket authority requires both a mount and actual access. PostgreSQL needs its own writable data volume and service-specific controls.");
      }
    },
    releaseIdentity: {
      initial: function () { return { tag: "D", approved: false, deployed: "P", result: "known good", message: "The discovery tag points to D. The running target is pinned to the previous digest P." }; },
      reduce: function (state, action) {
        if (action === "reset") return this.initial();
        var next = Object.assign({}, state);
        if (action === "move-tag") {
          next.tag = state.tag === "D" ? "E" : "D";
          next.message = "The discovery tag now points to " + next.tag + ". An explicit digest reference and the running artifact did not move.";
        }
        if (action === "approve" && !state.approved) {
          next.approved = true;
          next.message = "Digest D has a modeled approval. The running artifact is still " + state.deployed + ".";
        }
        if (action === "deploy" && state.approved && state.deployed === "P") {
          next.deployed = "D";
          next.result = "unverified";
          next.message = "The target selected digest D. Run the smoke check before calling it a successful release.";
        }
        if (action === "verify") {
          next.result = state.deployed === "D" ? "failed" : "passed";
          next.message = state.deployed === "D"
            ? "The seeded runtime regression fails for D. Preserve this observation and use the recorded previous digest P."
            : "The known-good digest P passes the modeled smoke check. In practice, inspect the active digest and repeat real regression tests.";
        }
        if (action === "rollback" && state.deployed === "D" && state.result === "failed") {
          next.deployed = "P";
          next.result = "unverified";
          next.message = "Digest P is selected again. Re-run verification; the database data was not rewound.";
        }
        return next;
      },
      view: function (state, context, id) {
        var tagOnly = context.mode === "tag";
        var drawing = '<rect class="cm-lane edge" x="20" y="42" width="720" height="110" rx="16"/>' +
          '<rect class="cm-lane data" x="20" y="165" width="720" height="104" rx="16"/>' +
          wire(252, 106, 350, 106, "lookup", "blue") +
          wire(252, 216, 350, 216, "pin", "good") +
          node(35, 67, 217, 76, "DISCOVERY TAG", "release", "blue", true) +
          node(350, 67, 230, 76, "TAG TARGET", "digest " + state.tag, "blue", true) +
          node(35, 177, 217, 76, "RUNNING TARGET", "approved reference", "green", true) +
          node(350, 177, 230, 76, "RUNNING IMAGE", "digest " + state.deployed + " · " + state.result, "green", true) +
          node(605, 177, 125, 76, "DATABASE", "unchanged", "neutral", true);
        var controls = controlGroup("Artifact identity", [
          button("move-tag", "Move release tag", null, false)
        ]);
        if (!tagOnly) controls += controlGroup("Release decision", [
          button("approve", "Approve digest D", null, state.approved),
          button("deploy", "Deploy digest D", null, !state.approved || state.deployed === "D"),
          button("verify", "Verify running digest", null, false),
          button("rollback", "Roll back to P", null, state.deployed !== "D" || state.result !== "failed")
        ]);
        controls += controlGroup("Start again", [button("reset", "Reset model", null, false)]);
        var subtitle = tagOnly ? "Move a name and watch the exact artifact stay put." : "Approve D, deploy it, detect a seeded regression, and verify a return to P.";
        return shell(id, tagOnly ? "A tag can move; a digest stays exact" : "Release an exact artifact; recover by digest", subtitle,
          stage(id, "Discovery tag digest and running release identity", state.message, drawing), controls, state.message,
          "D, E and P are illustrative labels, not valid registry coordinates. A real release uses an approved @sha256 digest, inspected runtime identity and smoke tests. Application rollback does not restore PostgreSQL data or reverse external effects.");
      }
    }
  };

  function mount(container, key, options) {
    if (!container || !models[key]) throw new Error("Unknown course model: " + key);
    if (instances.has(container)) instances.get(container)();
    var id = "cm-" + (++serial);
    var model = models[key];
    var state = model.initial();
    var alive = true;
    var settings = options || {};

    function draw(focusAction) {
      if (!alive) return;
      var context = worldContext(settings);
      container.innerHTML = model.view(state, context, id);
      if (focusAction) {
        var focusButton = Array.prototype.find.call(container.querySelectorAll("[data-cm-action]"), function (candidate) {
          return candidate.getAttribute("data-cm-action") === focusAction && !candidate.disabled;
        });
        if (focusButton) focusButton.focus({ preventScroll: true });
      }
    }
    function onClick(event) {
      var target = event.target.closest("[data-cm-action]");
      if (!target || !container.contains(target) || target.disabled) return;
      state = model.reduce(state, target.getAttribute("data-cm-action"), worldContext(settings));
      draw(target.getAttribute("data-cm-action"));
    }
    function onWorldChange() {
      if (key === "requestTrace" && state.fault === "no-tunnel" && worldContext(settings).execution !== "remote") {
        state = model.initial();
      }
      draw();
    }
    container.addEventListener("click", onClick);
    window.addEventListener("course:world-change", onWorldChange);
    draw();
    var destroy = function () {
      if (!alive) return;
      alive = false;
      container.removeEventListener("click", onClick);
      window.removeEventListener("course:world-change", onWorldChange);
      if (instances.get(container) === destroy) instances.delete(container);
    };
    instances.set(container, destroy);
    return destroy;
  }

  function autoMount(root) {
    var scope = root || document;
    var elements = [];
    if (scope.nodeType === 1 && scope.matches("[data-course-model]")) elements.push(scope);
    elements = elements.concat(Array.prototype.slice.call(scope.querySelectorAll("[data-course-model]")));
    var cleanups = elements.map(function (element) {
      var mode = element.getAttribute("data-course-context") || "release";
      return mount(element, element.getAttribute("data-course-model"), { context: { mode: mode } });
    });
    return function destroyAll() { cleanups.forEach(function (destroy) { destroy(); }); };
  }

  window.CourseModels = { mount: mount, autoMount: autoMount, keys: Object.keys(models) };
})();
