"use strict";

// All content is bundled: opening index.html requires no server or network.
// These small models explain relationships. They never execute Docker or emit evidence.
const chapters = [
  {
    id: "welcome",
    number: "00",
    nav: "Start here",
    title: "A change is only the beginning.<br><em>Learn to deliver it.</em>",
    subtitle:
      "A field guide for your first reliable service: understand the system, make a small change, test what matters, and learn how to recover.",
    meta: "Begin here · Your route through six CM/TD pairs",
    body: `
      <div class="hero-art" role="img" aria-label="An isometric conceptual diagram shows source, image and running service connected by delivery steps, with a feedback path returning to source.">
        <svg viewBox="0 0 900 315" aria-hidden="true">
          <defs><pattern id="grid" width="36" height="36" patternUnits="userSpaceOnUse"><path d="M 36 0 L 0 0 0 36" fill="none" stroke="#284259" stroke-width=".6"/></pattern><linearGradient id="face" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#4184ed"/><stop offset="1" stop-color="#155ed8"/></linearGradient></defs>
          <rect width="900" height="315" fill="url(#grid)"/>
          <path d="M718 256 V271 H182 V256" fill="none" stroke="#d28768" stroke-width="1.5" stroke-dasharray="5 6"/><path d="m177 263 5-9 5 9" fill="none" stroke="#d28768" stroke-width="1.5"/>
          <text x="450" y="293" text-anchor="middle" fill="#e8b497" font-size="11" font-family="Arial" letter-spacing="2">OBSERVE · LEARN · IMPROVE</text>
          <path d="M246 151 H375 M515 151 H645" fill="none" stroke="#8da9c6" stroke-width="1.5"/><path d="m366 145 9 6-9 6m270-6 9 6-9 6" fill="none" stroke="#8da9c6" stroke-width="1.5"/>
          <text x="302" y="129" text-anchor="middle" fill="#b9cce0" font-size="10" font-family="Arial" letter-spacing="1.3">BUILD + TEST</text><text x="578" y="129" text-anchor="middle" fill="#b9cce0" font-size="10" font-family="Arial" letter-spacing="1.3">DEPLOY + VERIFY</text>
          <g transform="translate(112 61)"><path d="m70 0 70 39-70 40L0 39z" fill="#d4deea"/><path d="m0 39 70 40v81L0 121z" fill="#8fa6c3"/><path d="m70 79 70-40v82l-70 39z" fill="#b7c8dc"/><path d="m21 83 13-7m-13 7 13 22m24-11-13 7m13-7-13-22" stroke="#173454" stroke-width="3" fill="none"/><text x="70" y="186" text-anchor="middle" fill="#f6f3eb" font-size="15" font-family="Georgia">The definition</text></g>
          <g transform="translate(380 61)"><path d="m70 0 70 39-70 40L0 39z" fill="#83b1fc"/><path d="m0 39 70 40v81L0 121z" fill="#1551b1"/><path d="m70 79 70-40v82l-70 39z" fill="url(#face)"/><path d="m89 94 32-18m-32 35 32-18m-32 35 32-18" stroke="#a8c9fc" stroke-width="3"/><text x="70" y="186" text-anchor="middle" fill="#f6f3eb" font-size="15" font-family="Georgia">The artifact</text></g>
          <g transform="translate(648 61)"><path d="m70 0 70 39-70 40L0 39z" fill="#efb391"/><path d="m0 39 70 40v81L0 121z" fill="#a9472c"/><path d="m70 79 70-40v82l-70 39z" fill="#cc7550"/><path d="m89 103 9 3 24-33" stroke="#fff0df" stroke-width="4" fill="none"/><text x="70" y="186" text-anchor="middle" fill="#f6f3eb" font-size="15" font-family="Georgia">The service</text></g>
        </svg>
        <div class="art-label">A teaching model of the delivery loop. The arrows require tests and human judgment; a tool does not make them reliable by itself.</div>
      </div>
      <section class="content-section"><span class="small-label">Welcome to the workshop</span><h2>You do not need to know Docker yet.</h2><p>You do need a place to begin, a way to tell whether something worked, and permission to pause when the result is surprising. This guide gives you those three things. Bring it to the lecture, revisit it before the lab, and use the questions to discover what you still need to practise.</p><p>We follow one supplied API from source code to a running, recoverable service. Programming a new application is not the task. Your work is to explain and control how this application is built, configured, connected, checked and recovered.</p><blockquote class="quote">Every delivery claim needs a versioned definition, a replayable test, runtime evidence, and a rollback or recovery path.</blockquote><p>That sentence is the course’s working standard. “It worked on my screen” is the start of a conversation. An exact version, an expected result, a recorded observation and an independently repeated test make the claim useful to someone else.</p></section>
      <section class="content-section"><h2>Six questions, one growing system.</h2><div class="chapter-map">
        <a href="#foundations"><span class="index">01</span><span><strong>What is actually running?</strong><small>Delivery, containers and lifecycle</small></span></a>
        <a href="#images"><span class="index">02</span><span><strong>What exactly did we build?</strong><small>Dockerfiles, layers and artifact identity</small></span></a>
        <a href="#runtime"><span class="index">03</span><span><strong>What must survive a replacement?</strong><small>Runtime contracts, networks and state</small></span></a>
        <a href="#operations"><span class="index">04</span><span><strong>Why is this service not ready?</strong><small>Compose, observation and recovery</small></span></a>
        <a href="#security"><span class="index">05</span><span><strong>What are we trusting?</strong><small>Boundaries, least privilege and supply chains</small></span></a>
        <a href="#delivery"><span class="index">06</span><span><strong>Can someone else deliver it safely?</strong><small>CI, verification, rollback and handoff</small></span></a>
      </div><p>The course has <strong>six 180-minute lectures and six 3-hour labs</strong>: 36 contact hours. The lab core is designed for 2 hours 20 minutes, with 40 minutes for recovery, verification and evidence packaging. The final project grows throughout the six labs.</p></section>
      <section class="content-section"><h2>Choose where Docker runs.</h2><p><strong>My Laptop</strong> is the recommended start: open a local terminal, with no SSH. <strong>My Own Cloud</strong> means your own Ubuntu server: SSH first, then do the same lab. <a href="../lab_portal/SETUP.html">Set up your environment</a>.</p><p>Engineer Mode shows Badr’s Hades reference. It is a walkthrough, not access to his server.</p><details><summary>Go deeper: how much guidance do I want?</summary><p>These optional practice choices change support, not grades.</p><div class="route-selector" role="group" aria-label="Explore a learning route"><button data-route="guided" aria-pressed="true" type="button">Guided</button><button data-route="independent" aria-pressed="false" type="button">Independent</button><button data-route="extension" aria-pressed="false" type="button">Extension</button></div><div id="route-detail" class="route-detail" aria-live="polite"></div></details></section>
      <section class="content-section"><h2>A reliable rhythm for each lab.</h2><div class="concept-grid three-columns"><article class="concept-card"><span class="index">1.</span><h3>Predict, then act.</h3><p>Say which state should change. Check the environment and the command before running it.</p></article><article class="concept-card"><span class="index">2.</span><h3>Observe, then explain.</h3><p>Record the actual result and exit status. When they differ, test one hypothesis at a time.</p></article><article class="concept-card"><span class="index">3.</span><h3>Commit, then replay.</h3><p>Your partner accepts the exact commit and becomes the sole Docker driver for the replay.</p></article></div><div class="margin-note"><strong>Before TD1</strong>Follow <a href="../lab_portal/TD00.html">TD0</a> to make Docker work. You do not need a school server. The <a href="../lab_portal/index.html">Lab Portal</a> tells you what to do next.</div><p>If you share a Docker host with your partner, let one person type while the other predicts and checks; then switch roles.</p></section>
      <section class="content-section"><h2>Use one page for each job.</h2><p>You are in the Companion to understand ideas. <a href="../lab_portal/index.html">Do the lab</a>, <a href="../project_portal/index.html">see your growing project</a>, or <a href="../reading/README.html">review the e-book</a>. These pages work offline; external references require the Internet.</p></section>`,
    sources: [
      ["Official project brief", "../reading/3_project/PROJECT_BRIEF.html"],
      ["Authoritative student journey", "../project_portal/index.html"],
      ["Lab route", "../lab_portal/index.html"],
    ],
  },
  {
    id: "foundations",
    number: "01",
    nav: "Delivery & containers",
    title: "A container is a process.<br><em>Give it a clear job.</em>",
    subtitle:
      "Begin with the running system. Docker makes packaging and process isolation practical; reliable delivery still depends on people, feedback and evidence.",
    meta: "CM1 / TD1 · Foundations · 180-minute session + retrieval",
    lecture: "CM1/index.html",
    labPortal: "td01",
    interactiveLead: "<details class='model-accordion'><summary>Play: one image can run two containers</summary><div data-course-model='imageLifecycle'></div></details>",
    body: `
      <section class="content-section"><h2>Follow the change, not the tool list.</h2><p>Imagine the API now reports a new version. A developer commits the change. A build produces an image. Tests exercise the behavior. Someone authorizes deployment, verifies the running service and watches the result. If the service regresses, the team needs a recovery decision and a working path back.</p><p>DevOps concerns this whole flow: the handoffs, shared responsibility and feedback that let people improve a service. Docker is the first delivery system we use to make those relationships visible. Kubernetes later introduces scheduling and reconciliation across a cluster. They are not two halves of DevOps.</p><div class="concept-grid"><article class="concept-card"><span class="index">Image</span><h3>A packaged definition.</h3><p>Read-only image layers and configuration used to create containers. An image is not a running process.</p></article><article class="concept-card"><span class="index">Container</span><h3>A runtime instance.</h3><p>An isolated process environment created from an image, with runtime configuration and its own writable layer.</p></article><article class="concept-card"><span class="index">Registry</span><h3>A place for artifacts.</h3><p>A service that stores and distributes images. It does not run your application for you.</p></article><article class="concept-card"><span class="index">Virtual machine</span><h3>A separate guest kernel.</h3><p>A VM includes its own operating system kernel. Linux containers on the same host share that host’s kernel.</p></article></div><p>A container’s main process gives the container its lifetime. When that process exits, the container stops. Its record and writable layer usually remain until removal. Restarting the same container and creating a replacement are different operations.</p></section>
      <section class="content-section"><h2>Explore the lifecycle.</h2><p>Predict the next state, then use a control. This simplified model assumes the application starts successfully and stays running. Real processes can fail immediately; inspect state and logs before concluding that a start succeeded.</p><div class="diagram"><div class="diagram-head"><h3>From definition to running process</h3><span class="sim-label">Conceptual simulation</span></div><div class="diagram-body"><div class="lifecycle-track" aria-hidden="true"><div class="state-node" data-state="absent">Not created</div><span class="state-arrow">→</span><div class="state-node" data-state="created">Created</div><span class="state-arrow">→</span><div class="state-node" data-state="running">Running</div><span class="state-arrow">⇄</span><div class="state-node" data-state="stopped">Stopped</div></div><div class="controls" aria-label="Simulated lifecycle controls"><button data-life="create" type="button">Create</button><button data-life="start" type="button">Start</button><button data-life="stop" type="button">Stop</button><button data-life="remove" type="button">Remove</button><button data-life="reset" type="button">Reset model</button></div><p id="lifecycle-result" class="sim-state" role="status"></p></div><p class="diagram-caption">No commands run. The image remains available in every state; this model changes only the container instance.</p></div></section>
      <section class="content-section"><h2>A port is a boundary, not an invitation.</h2><p>The application may listen on port 8000 inside its container. That does not automatically make it reachable from your laptop. A published host port creates another route, and the address you bind matters.</p><pre class="terminal"><code><span class="prompt">Conceptual mapping</span>
My Laptop: browser → local 127.0.0.1:8080 → container port
My Own Cloud: browser → SSH tunnel → server 127.0.0.1:8080 → container port</code></pre><p class="terminal-caption">This is a diagram, not a command. TD1 publishes container port 8080. Later the API uses 8000 internally. Follow the port mapping in the current lab.</p><p>The loopback binding limits the host publication to the host itself; an SSH tunnel carries access only when the host is remote. Local students open their browser directly. Do not replace a loopback address with all interfaces to make a browser test pass. First identify where the request starts and which boundary it is trying to cross.</p><div class="margin-note"><strong>A useful first habit</strong>Before a command, finish this sentence: “I expect this to change ___, and I will check ___.” After a command, inspect the actual state. A successful exit status alone does not prove the application serves the intended response.</div></section>
      <section class="content-section"><h2>Bring one honest claim to TD1.</h2><p>“The container was recreated from the approved image, reached the expected state and served the expected response through the approved local route.” Support it with the baseline, the image identity, lifecycle test cards, inspection and logs. Your partner should be able to reproduce the claim from the committed definition.</p><details><summary>I am lost in the terminal. What should I do first?</summary><p>Pause the Docker work. Identify the current host, user and directory, then use the <a href="../lab_portal/SETUP.html">environment setup</a>. Record the first unexpected result. Accumulating commands on an unknown host makes the diagnosis harder.</p></details></section>`,
    quiz: {
      question:
        "You stop a container, then start the same container. Which statement is supported?",
      options: [
        "Docker has built a new image from the current source.",
        "The same container instance can resume; this is not proof of a clean recreation.",
        "Every file written by the application must have disappeared.",
      ],
      answer: 1,
      explanations: [
        "Stopping and starting does not run an image build. Source changes do not alter an existing image automatically.",
        "Correct. Stop/start uses the existing container, including its writable layer. Prove recreation separately by creating a replacement from the intended image.",
        "A stopped container retains its writable layer until removal. Persistence also depends on any mounted storage.",
      ],
    },
    pdf: "CM1_delivery_system_and_container_model.pdf",
    sources: [
      [
        "Docker: What is a container?",
        "https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-a-container/",
      ],
      [
        "Docker Engine: container lifecycle and run",
        "https://docs.docker.com/engine/containers/run/",
      ],
      [
        "Docker: publishing and exposing ports",
        "https://docs.docker.com/get-started/docker-concepts/running-containers/publishing-ports/",
      ],
      [
        "DORA: continuous delivery",
        "https://dora.dev/capabilities/continuous-delivery/",
      ],
    ],
  },
  {
    id: "images",
    number: "02",
    nav: "Reproducible images",
    title: "Name the artifact.<br><em>Then make it traceable.</em>",
    subtitle:
      "A Dockerfile describes a build. A digest identifies content. A Git revision identifies source. Reliable delivery connects all three without treating them as interchangeable.",
    meta: "CM2 / TD2 · Image engineering · 180-minute session + retrieval",
    lecture: "CM2/index.html",
    labPortal: "td02",
    interactiveLead: "<details class='model-accordion'><summary>Play: move a tag without moving its digest</summary><div data-course-model='releaseIdentity' data-course-context='tag'></div></details>",
    body: `
      <section class="content-section"><h2>The build context is part of the input.</h2><p>Docker does not magically know which files belong to the application. The build context defines the files available to the builder. A broad context can copy unnecessary material and, more seriously, secrets. Use a deliberate context and a <code>.dockerignore</code> file before the first build.</p><p>A Dockerfile is an ordered sequence. The builder can reuse cached work when the relevant instruction and inputs match. Copying frequently changing application code before dependencies can invalidate useful cache work. Copying dependency definitions first often makes rebuilds faster. Measure that difference with the same test conditions; “cache exists” is not a performance result.</p><div class="table-scroll"><table><thead><tr><th>Input or step</th><th>Question to ask</th><th>Useful evidence</th></tr></thead><tbody><tr><td>Base image</td><td>Which exact content and platform did I start from?</td><td>Approved reference, digest and platform</td></tr><tr><td>Dependencies</td><td>Are versions and build inputs controlled?</td><td>Lock file and package installation output</td></tr><tr><td>Build context</td><td>Which files can reach the builder?</td><td>Context definition and ignore rules</td></tr><tr><td>Application metadata</td><td>Can the image be traced back to source?</td><td>Full Git SHA and image revision label</td></tr></tbody></table></div></section>
      <section class="content-section"><h2>A build stage is not the runtime.</h2><p>A multi-stage build can compile or prepare dependencies in one stage and copy the required artifacts into a smaller runtime stage. The runtime generally does not need the compiler, test tooling or the whole source workspace. A smaller runtime has fewer components to maintain, but size alone does not establish security.</p><div class="diagram"><div class="diagram-head"><h3>Only the required artifacts cross the boundary</h3><span class="sim-label">Conceptual diagram</span></div><div class="diagram-body"><svg class="diagram-svg" viewBox="0 0 720 190" role="img" aria-label="Build stage contains source, dependency lock and build tools. Selected artifacts are copied to the runtime stage containing application, runtime dependencies and non-root user configuration."><rect x="1" y="1" width="280" height="178" rx="6" fill="#e8eef9" stroke="#b6cbed"/><text x="22" y="34" font-size="15" fill="#155ed8" font-weight="bold">BUILD STAGE</text><text x="22" y="68" font-size="14" fill="#172e46">Source + dependency lock</text><text x="22" y="96" font-size="14" fill="#172e46">Build tools + intermediate files</text><text x="22" y="147" font-size="12" fill="#526271">Produces selected application artifacts</text><path d="M296 90 H418m-10-7 10 7-10 7" fill="none" stroke="#a9472c" stroke-width="2"/><text x="357" y="69" text-anchor="middle" font-size="10" fill="#a9472c">COPY</text><rect x="434" y="1" width="285" height="178" rx="6" fill="#f6f3eb" stroke="#dcded7"/><text x="455" y="34" font-size="15" fill="#172e46" font-weight="bold">RUNTIME STAGE</text><text x="455" y="68" font-size="14" fill="#172e46">Application + runtime dependencies</text><text x="455" y="96" font-size="14" fill="#172e46">Non-root runtime configuration</text><text x="455" y="147" font-size="12" fill="#526271">No requirement to carry the build toolchain</text></svg></div><p class="diagram-caption">The exact stages and copy paths belong in the lab’s Dockerfile. This illustration is not a complete Dockerfile.</p></div><p>Set an explicit non-root runtime user and ensure it can access the files it actually needs. A successful build cannot prove those permissions work during execution. Start the image and test the runtime behavior.</p></section>
      <section class="content-section"><h2>A tag is a name. A digest identifies content.</h2><p>A tag such as <code>api:coursework</code> can be moved to another image. A tag made from a Git SHA is a useful convention, but registries do not make it immutable merely because it looks like a revision. A digest identifies the referenced registry content; the digest and selected platform also need careful treatment when the reference is an image index.</p><pre class="terminal"><code><span class="prompt">Illustrative identity record — not deployable values</span>
build-source SHA: &lt;full Git commit used by the builder&gt;
registry name:    ghcr.io/&lt;approved namespace&gt;/&lt;image&gt;
release reference: &lt;registry name&gt;@sha256:&lt;manifest digest&gt;
platform:         linux/amd64</code></pre><p>The <strong>build-source SHA</strong> names the commit used to construct the image. The OCI revision label and <code>/version</code> report that source identity. The <strong>submission SHA</strong> may come later, because it commits the resulting observations and evidence. These two commit identifiers may legitimately differ. Connect them through the recorded build and evidence history; do not rebuild simply to make every SHA string identical.</p><p>Pinning inputs reduces uncontrolled change. It does not automatically guarantee byte-for-byte reproducible rebuilds: timestamps, package resolution, tooling and build settings can still matter. Distinguish “I can pull the same released artifact” from “I independently rebuilt identical bytes.” Claim only the result you tested.</p><div class="margin-note"><strong>A digest is not a safety certificate</strong>A digest can identify a vulnerable image perfectly. Pair artifact identity with tests, scanner results, an SBOM and a reasoned decision about remaining risk.</div></section>
      <section class="content-section"><h2>The TD2 evidence question.</h2><p>Can your partner name the exact source, rebuild under the documented conditions, inspect the resulting metadata, and pull the approved release reference by digest? Record the build conditions, the cold and warm observations where requested, health/version responses and registry identity. Never put a registry token in a screenshot or command transcript.</p></section>`,
    quiz: {
      question:
        "The tag api:abc123 exists in the registry. What does that alone prove?",
      options: [
        "Its content can never change because the tag resembles a Git SHA.",
        "The registry currently associates that name with content; provenance and immutability still need evidence.",
        "The image has passed all tests and is safe to deploy.",
      ],
      answer: 1,
      explanations: [
        "Tag names are mutable references unless separately controlled. A revision-shaped tag is a convention, not an inherent registry guarantee.",
        "Correct. Record the digest, source revision and test results separately, then check that they refer to the same release.",
        "A registry tag says nothing by itself about test execution, vulnerabilities or runtime behavior.",
      ],
    },
    pdf: "CM2_reproducible_image_engineering.pdf",
    sources: [
      [
        "Docker: build context and .dockerignore",
        "https://docs.docker.com/build/concepts/context/",
      ],
      [
        "Docker: build cache invalidation",
        "https://docs.docker.com/build/cache/invalidation/",
      ],
      [
        "Docker: multi-stage builds",
        "https://docs.docker.com/build/building/multi-stage/",
      ],
      [
        "Docker: building best practices",
        "https://docs.docker.com/build/building/best-practices/",
      ],
      [
        "OCI Image Specification",
        "https://github.com/opencontainers/image-spec/blob/main/spec.md",
      ],
    ],
  },
  {
    id: "runtime",
    number: "03",
    nav: "Runtime & state",
    title: "Replace the container.<br><em>Keep what matters.</em>",
    subtitle:
      "An image is only part of the contract. A running service also needs configuration, reachable dependencies, deliberate storage and a tested shutdown and recovery path.",
    meta: "CM3 / TD3 · Runtime contracts · 180-minute session + two explorations",
    lecture: "CM3/index.html",
    labPortal: "td03",
    interactiveLead: "<details class='model-accordion'><summary>Play: where does localhost lead?</summary><div data-course-model='networkPath'></div></details><details class='model-accordion'><summary>Play: who can reach PostgreSQL by service name?</summary><div data-course-model='privateDns'></div></details>",
    body: `
      <div class="margin-note"><strong>From the small model to the full stack</strong>The network model in this chapter isolates the early API/database exercise. The later Compose stack publishes only the reverse proxy on host loopback: proxy and API share the edge network; API and PostgreSQL share the data network. PostgreSQL has no host publication. Follow the lab definition for the stage you are executing.</div>
      <section class="content-section"><h2>Write down what the service expects.</h2><p>A runtime contract connects the artifact to its operating conditions: image identity, process and user, ports, configuration, health/readiness, persistent state, resources and shutdown behavior. Without that agreement, a service can be correct in one shell and fail in another.</p><p>The course API separates <code>/healthz</code>, <code>/readyz</code> and <code>/version</code>. Health concerns the process’s ability to respond; readiness concerns its ability to do the required work, including the dependency checks defined by the application. Version reports embedded build-source metadata; it does not independently prove the registry digest. Read the supplied endpoint contract rather than assuming every project uses these paths the same way.</p><p>On shutdown, the main process must receive and handle the stop signal. An application that finishes a bounded in-flight request and exits cleanly behaves differently from one killed after a timeout. The exact signal path, timeout and observed result belong in the evidence.</p></section>
      <section class="content-section"><h2>Ask “reachable from where?”</h2><p>Inside the API container, <code>localhost</code> refers to that container’s own network namespace. The database is reached by its service name on the shared private network. A container port, a host publication and an SSH tunnel are different parts of the route.</p><div class="diagram"><div class="diagram-head"><h3>Private service network — cloud example</h3><span class="sim-label">Conceptual simulation</span></div><div class="diagram-body"><svg class="diagram-svg" viewBox="0 0 720 240" role="img" aria-labelledby="network-title network-desc"><title id="network-title">One host and a private API/database network</title><desc id="network-desc">This model illustrates My Own Cloud. My Laptop uses local loopback directly. An off-host browser cannot directly reach host loopback. An SSH tunnel reaches the loopback-published API. The API reaches the database by service name on the private network. Database publication is disabled.</desc><rect x="223" y="10" width="487" height="217" rx="8" fill="#f6f3eb" stroke="#dcded7"/><text x="242" y="35" font-size="11" fill="#526271">LAB HOST</text><rect x="376" y="54" width="317" height="153" rx="7" fill="#e8eef9" stroke="#b6cbed"/><text x="394" y="77" font-size="10" fill="#155ed8">PRIVATE CONTAINER NETWORK</text><rect x="12" y="101" width="139" height="64" rx="5" fill="#fffefa" stroke="#aeb8bc"/><text x="81" y="129" font-size="13" fill="#172e46" text-anchor="middle">Your laptop</text><text x="81" y="148" font-size="10" fill="#526271" text-anchor="middle">Outside the lab host</text><rect x="396" y="100" width="100" height="64" rx="5" fill="#fffefa" stroke="#155ed8"/><text x="446" y="137" font-size="14" fill="#172e46" text-anchor="middle">API</text><rect x="571" y="100" width="100" height="64" rx="5" fill="#fffefa" stroke="#155ed8"/><text x="621" y="137" font-size="14" fill="#172e46" text-anchor="middle">Database</text><path id="network-front" d="M153 132 H395" fill="none" stroke="#a9472c" stroke-width="2" stroke-dasharray="5 5"/><text x="270" y="117" font-size="10" fill="#526271" text-anchor="middle">Host loopback publication</text><path d="M497 132 H570m-8-6 8 6-8 6" fill="none" stroke="#155ed8" stroke-width="2"/><text x="534" y="183" font-size="10" fill="#155ed8" text-anchor="middle">Service DNS</text></svg><label class="network-option"><input id="tunnel-toggle" type="checkbox"><span>Cloud example: use an SSH tunnel for the laptop request.</span></label><div class="controls" aria-label="Simulated network probes"><button data-probe="browser" type="button">Probe laptop → API</button><button data-probe="database" type="button">Probe API → database</button><button data-probe="public-db" type="button">Probe Internet → database</button></div><p id="network-result" class="sim-state" role="status">Choose a probe. Assumptions: API and database are running, share the intended network, and use valid credentials. The database has no host publication.</p></div><p class="diagram-caption">A topology model, not a firewall or connectivity test. Real evidence requires probes from the documented origins and inspection of publication/firewall state.</p></div><p>A denied browser request does not prove every public route is closed. State where you tested from, what you inspected and what the checks cannot establish. Docker publication and the provider firewall both matter; UFW alone is not the course’s exposure control.</p></section>
      <section class="content-section"><h2>Container lifetime and data lifetime differ.</h2><p>The container’s writable layer is tied to that container. A named volume has an independent lifecycle, so a replacement can reuse it. A volume is not a backup: deletion, corruption or an unsafe operation can still destroy the data.</p><div class="diagram"><div class="diagram-head"><h3>What survives a replacement?</h3><span class="sim-label">Conceptual simulation</span></div><div class="diagram-body"><div class="data-stores"><div class="data-store"><h4>Container writable layer</h4><div id="layer-records"></div></div><div class="data-store"><h4>Named volume</h4><div id="volume-records"></div></div></div><div class="controls" aria-label="Simulated storage controls"><button data-store="write" type="button">Write a sample record</button><button data-store="recreate" type="button">Recreate container</button><button data-store="backup" type="button">Save model backup</button><button data-store="delete" type="button">Delete model volume</button><button data-store="restore" type="button">Restore model backup</button><button data-store="reset" type="button">Reset model</button></div><p id="storage-result" class="sim-state" role="status"></p></div><p class="diagram-caption">Sample records exist only in this page’s memory. Backup and restoration here are illustrations; no database dump, checksum or real recovery evidence is produced.</p></div><p>In TD3, use the approved database backup method and record a checksum for the backup artifact. A matching checksum shows that the saved artifact has not changed relative to that recorded value; it does not prove the backup is logically correct. Restore into the authorized target and compare the required application/database results.</p><div class="margin-note"><strong>Destruction needs an exact target</strong>The real lab’s deletion exercise has named resources and a recovery procedure. The “delete” control above affects only a toy model. It is not authorization for a global Docker prune or deletion of an unknown volume.</div></section>
      <section class="content-section"><h2>The TD3 evidence question.</h2><p>Can you prove service discovery, non-exposure, persistence across replacement and restoration after the specified loss? Explain which data survives each action. Include the observed shutdown behavior and the runtime contract draft, then ask your partner to replay the committed sequence.</p></section>`,
    quiz: {
      question:
        "The database data survives container replacement because it is in a named volume. What remains unproven?",
      options: [
        "Whether a backup can be restored after the volume itself is lost.",
        "Whether the volume has an independent lifecycle.",
        "Whether stopping a container always deletes every named volume.",
      ],
      answer: 0,
      explanations: [
        "Correct. Persistence across container replacement and recovery after volume loss are separate claims. Test the backup and restore path explicitly.",
        "The successful replacement provides evidence for this particular persistence path. It still does not test backup recovery.",
        "Stopping a container does not inherently delete its named volume. Do not infer storage deletion from a process-state change.",
      ],
    },
    pdf: "CM3_runtime_contracts_networks_and_state.pdf",
    sources: [
      [
        "Docker: networking overview",
        "https://docs.docker.com/engine/network/",
      ],
      [
        "Docker: port publishing",
        "https://docs.docker.com/engine/network/port-publishing/",
      ],
      [
        "Docker: volumes, backup and restoration",
        "https://docs.docker.com/engine/storage/volumes/",
      ],
      [
        "Docker: container stop behavior",
        "https://docs.docker.com/reference/cli/docker/container/stop/",
      ],
      [
        "Docker: Ubuntu firewall limitations",
        "https://docs.docker.com/engine/install/ubuntu/#firewall-limitations",
      ],
    ],
  },
  {
    id: "operations",
    number: "04",
    nav: "Compose & operations",
    title: "Running is a state.<br><em>Ready is a claim.</em>",
    subtitle:
      "Compose describes the services that belong together. Diagnosis connects that definition to observation, one testable hypothesis at a time.",
    meta: "CM4 / TD4 · Reliable operations · 180-minute session + retrieval",
    lecture: "CM4/index.html",
    labPortal: "td04",
    interactiveLead: "<div data-course-model='requestTrace'></div>",
    body: `
      <section class="content-section"><h2>Make the system legible.</h2><p>The API, PostgreSQL database and reverse proxy form one course stack. Compose records the service images, networks, volumes, configuration and runtime constraints in a reviewable definition. It gives the team a shared way to create and inspect that stack.</p><p>Review the effective Compose configuration before starting it. Variable substitution, overrides and relative paths can make the effective definition differ from what you thought a single YAML file meant. A syntax-valid definition still needs runtime testing.</p><div class="concept-grid"><article class="concept-card"><span class="index">Running</span><h3>The process is alive.</h3><p>A process can be alive while it retries a dependency, serves the wrong version or cannot complete useful work.</p></article><article class="concept-card"><span class="index">Ready</span><h3>The required work can succeed.</h3><p>Readiness is application-specific. Test the dependencies and behavior that the endpoint contract defines.</p></article></div><p>Compose can use a dependency condition such as <code>service_healthy</code> to wait during startup. That does not continuously repair every later dependency failure. A health check reports status; a Docker restart policy responds to process exit under its configured conditions. “Unhealthy” alone does not mean Docker will restart the process.</p></section>
      <section class="content-section"><h2>A small incident, examined carefully.</h2><p>The reverse proxy answers, but a request requiring the database fails. That observation narrows the problem: the request reached at least one service. It does not yet distinguish an application configuration error from a dependency, permission or data problem.</p><div class="table-scroll"><table><thead><tr><th>Step</th><th>Reasoning move</th><th>Example observation</th></tr></thead><tbody><tr><td>1. State the symptom</td><td>Record origin, endpoint, expected result and actual response.</td><td>Proxy route answers; readiness is not successful.</td></tr><tr><td>2. Inspect relevant state</td><td>Check service health and bounded logs at the matching time.</td><td>API logs report a database connection error.</td></tr><tr><td>3. Make a hypothesis</td><td>Choose one cause that could explain that error.</td><td>The configured database hostname may be incorrect.</td></tr><tr><td>4. Test and decide</td><td>Inspect the effective configuration and test the intended name.</td><td>A mismatch supports a targeted correction.</td></tr><tr><td>5. Recover and regress</td><td>Apply the smallest approved change; repeat the failed and previously passing checks.</td><td>Readiness and the application check now pass.</td></tr></tbody></table></div><p>This is an example of reasoning, not the solution to every seeded incident. A different error requires a different hypothesis. Preserve useful failed attempts and explain why you changed direction.</p></section>
      <section class="content-section"><h2>Give each instrument one job.</h2><p><strong>Logs</strong> describe events emitted by a process. <strong>Inspection</strong> reveals configured and observed runtime properties. <strong>Events</strong> provide lifecycle history. <strong>Stats</strong> show sampled resource use. None is a complete explanation on its own.</p><p>A memory limit makes a resource boundary explicit, but selecting a number does not prove it is suitable. Describe the workload you tested, observe the result and record the limitation. Similarly, restarting a service may remove the symptom without establishing the cause.</p><blockquote class="quote">A useful incident record lets the next person understand your decision without inheriting your terminal session.</blockquote><div class="margin-note"><strong>Keep the recovery surface small</strong>Target the pair’s named Compose project and follow its recovery runbook. A host-wide cleanup may erase the very evidence you need and affect the other account sharing the daemon.</div></section>
      <section class="content-section"><h2>The TD4 evidence question.</h2><p>Can someone reproduce your stack, observe its readiness, diagnose the assigned fault from recorded evidence and follow the documented recovery? Include the failing check, the hypothesis, the discriminating test, the correction and regression checks. Compose is useful single-host operations tooling; the course does not claim that this stack is highly available orchestration.</p></section>`,
    quiz: {
      question:
        "The API process is still running, but its health check reports unhealthy. Its restart policy is on-failure. What should you expect?",
      options: [
        "The health status alone guarantees a restart.",
        "Docker automatically replaces the database volume.",
        "The health result is evidence to investigate; on-failure concerns a non-zero process exit.",
      ],
      answer: 2,
      explanations: [
        "A health status transition does not by itself trigger Docker restart policies. Check process exit and the configured policy separately.",
        "No. Health checks do not authorize or trigger storage replacement. Destructive recovery would require an explicit, scoped procedure.",
        "Correct. Inspect why the health check fails. A live process can be unhealthy, and on-failure is tied to process termination with a non-zero exit status.",
      ],
    },
    pdf: "CM4_compose_and_reliable_operations.pdf",
    sources: [
      [
        "Docker Compose: startup order and service_healthy",
        "https://docs.docker.com/compose/how-tos/startup-order/",
      ],
      [
        "Docker: restart policies",
        "https://docs.docker.com/engine/containers/start-containers-automatically/",
      ],
      [
        "Docker: health check semantics",
        "https://docs.docker.com/reference/dockerfile/#healthcheck",
      ],
      ["Docker: container logs", "https://docs.docker.com/engine/logging/"],
      [
        "Docker Compose: effective configuration",
        "https://docs.docker.com/reference/cli/docker/compose/config/",
      ],
    ],
  },
  {
    id: "security",
    number: "05",
    nav: "Security & trust",
    title: "Reduce the authority.<br><em>Explain the risk that remains.</em>",
    subtitle:
      "Container security begins with boundaries and permissions. Scanners and SBOMs add useful evidence when you can connect their findings to the actual artifact and runtime.",
    meta: "CM5 / TD5 · Security and supply chain · 180-minute session + retrieval",
    lecture: "CM5/index.html",
    labPortal: "td05",
    interactiveLead: "<div data-course-model='privilegeBoundary'></div>",
    body: `
      <section class="content-section"><h2>Start with an asset and a route.</h2><p>Consider a stolen registry credential, a vulnerable dependency, an exposed database or access to the Docker socket. Each creates a different route to harm. A useful threat model names the asset, who could affect it, the boundary they would cross and the control you will test.</p><p>On a Linux Docker host, membership of the Docker group is effectively root-equivalent. Non-root execution <em>inside</em> a container does not reduce the host authority of someone who controls the daemon. That is why unrelated teams do not share a Docker daemon, and why you must check which Docker context a command will change. Docker Desktop places the Linux daemon inside its VM.</p><div class="concept-grid"><article class="concept-card"><span class="index">Build boundary</span><h3>Control what enters the image.</h3><p>Review base images, dependencies, the context and build inputs. Keep credentials out of image layers and Git.</p></article><article class="concept-card"><span class="index">Runtime boundary</span><h3>Control what the process can do.</h3><p>Use the approved UID, drop unneeded capabilities, constrain writes and publish only the required local route.</p></article><article class="concept-card"><span class="index">Host boundary</span><h3>Keep host authority explicit.</h3><p>Do not mount the Docker socket, host root or sensitive host paths into the application.</p></article><article class="concept-card"><span class="index">Evidence boundary</span><h3>Keep the record safe to share.</h3><p>Logs and screenshots can leak tokens and personal data. Record the needed observation with secrets redacted.</p></article></div></section>
      <section class="content-section"><h2>Hardening must preserve the job.</h2><p>A read-only root filesystem removes a class of writes, but some programs still need a defined temporary directory. Dropping capabilities reduces authority, but you must test the legitimate behavior that remains. Removing a permission and breaking the service is an observation, not a completed security improvement.</p><div class="table-scroll"><table><thead><tr><th>Control</th><th>Allowed behavior to prove</th><th>Denied behavior to prove</th></tr></thead><tbody><tr><td>Non-root runtime UID</td><td>The API starts and serves its contract.</td><td>The process does not run with UID 0.</td></tr><tr><td>Read-only filesystem</td><td>The approved writable path supports required temporary work.</td><td>A write to an otherwise UID-writable root-filesystem path fails under the restriction.</td></tr><tr><td>Private database</td><td>The API reaches the database over the service network.</td><td>An off-host client cannot use an unintended public database route.</td></tr><tr><td>Secret handling</td><td>The process receives the approved configuration.</td><td>The submitted definitions and evidence contain no secret value.</td></tr></tbody></table></div><p>A failed write to <code>/etc</code> by a non-root user does not establish that the root filesystem is read-only: ordinary permissions can produce that failure. Inspect <code>HostConfig.ReadonlyRootfs</code>, then compare an otherwise identical bounded control using a path the runtime UID could normally write. Keep the UID, image and capabilities constant; exclude tmpfs and volume paths from that probe. Also verify that approved temporary writes and health checks still pass.</p><p>Use the course’s exact accepted controls and tests in TD5. The table explains the positive/negative-test pattern; it is not a complete admission policy.</p></section>
      <section class="content-section"><h2>Separate inventory, findings and decisions.</h2><p>An <strong>SBOM</strong> records software components identified in the artifact. A <strong>vulnerability scan</strong> compares identified components against a vulnerability database under the scanner’s coverage and configuration. A <strong>risk decision</strong> considers the finding, reachability, exploit conditions, available remediation and remaining uncertainty.</p><p>Record the image digest, scanner version, database update context, command configuration and result. If the scan was run against one artifact while deployment used another, the evidence chain is broken. Zero reported vulnerabilities does not prove that no vulnerabilities exist.</p><pre class="terminal"><code><span class="prompt">A reasoned triage record asks</span>
Which component and finding?
Which exact image was examined?
What is the known impact and uncertainty?
What can we change now?
What remains, who owns it, and when is it reviewed?</code></pre><div class="margin-note"><strong>Secret “hidden” is not secret “protected”</strong>A value omitted from the visible application screen can still exist in image history, Git history, environment inspection or logs. Never use a real credential in an illustrative example or evidence screenshot.</div></section>
      <section class="content-section"><h2>The TD5 evidence question.</h2><p>Can you explain the threat boundary, demonstrate the controls before and after hardening, and show that required behavior still works? Include the SBOM, scanner output, triage and residual-risk note. Advanced tooling does not compensate for an exposed database, missing recovery evidence or a leaked secret.</p></section>`,
    quiz: {
      question:
        "A scanner reports zero vulnerabilities for the submitted image. Which conclusion is justified?",
      options: [
        "The image is secure under all possible runtime configurations.",
        "The configured scan reported no findings within its coverage at that time; runtime controls and residual risk still require review.",
        "The image does not need an SBOM or a runtime test.",
      ],
      answer: 1,
      explanations: [
        "The scan does not establish host isolation, safe configuration or the absence of unknown vulnerabilities. Keep the claim within the observation.",
        "Correct. Record the scan context and artifact identity, then connect it with runtime tests and the documented threat model.",
        "Inventory and runtime behavior answer different questions. A vulnerability scan does not replace either.",
      ],
    },
    pdf: "CM5_container_and_supply_chain_security.pdf",
    sources: [
      [
        "NIST SP 800-190: Application Container Security Guide",
        "https://csrc.nist.gov/pubs/sp/800/190/final",
      ],
      [
        "Docker: Linux post-installation and Docker-group authority",
        "https://docs.docker.com/engine/install/linux-postinstall/",
      ],
      ["Docker: Engine security", "https://docs.docker.com/engine/security/"],
      [
        "Docker: build secrets",
        "https://docs.docker.com/build/building/secrets/",
      ],
      [
        "Docker: SBOM attestations",
        "https://docs.docker.com/build/metadata/attestations/sbom/",
      ],
    ],
  },
  {
    id: "delivery",
    number: "06",
    nav: "Release & recovery",
    title: "Automate the checks.<br><em>Keep the decision accountable.</em>",
    subtitle:
      "A pipeline gives the team a repeatable sequence. A release becomes defensible when the source, tested artifact, deployed runtime and recovery record agree.",
    meta: "CM6 / TD6 · Delivery and handoff · 180-minute session + exploration",
    lecture: "CM6/index.html",
    labPortal: "td06",
    interactiveLead: "<details class='model-accordion'><summary>Play: follow the exact digest through failure and rollback</summary><div data-course-model='releaseIdentity' data-course-context='release'></div></details>",
    body: `
      <section class="content-section"><h2>Connect the identities through the pipeline.</h2><p>The committed build candidate enters CI. The course workflow tests the source, then builds and publishes one <strong>private candidate</strong> to the approved GHCR location. It scans and inventories that exact published digest before an approval decision. A failed scan blocks promotion even though the private candidate already exists in the registry. Publication is not approval or deployment.</p><p>The run must report the build-source revision, Git-SHA tag, immutable registry digest, scan result and SBOM. Deployment selects the approved digest without rebuilding the image. Runtime inspection checks the deployed reference; <code>/version</code> checks embedded source metadata. Neither observation replaces the other.</p><pre class="terminal"><code><span class="prompt">Release identity chain</span>
build-source Git SHA
  → workflow run for that source
  → published private candidate digest
  → scan + SBOM for that exact digest
  → approved deployment reference
  → observed runtime image + /version
  → regression and recovery record</code></pre><p>The final submission commit packages evidence created after the build, so its SHA can differ from the build-source SHA. Record the relationship instead of demanding equality between those two identifiers. The source reported by CI and image metadata must agree, and the deployed artifact must agree with the scanned candidate digest.</p><p>Keep the registry credentials scoped to their job and use the course workflow’s permission model. Do not expose tokens in workflow output or pass privileged credentials to untrusted submission code. Instructor admission and isolated replay remain separate from the student’s own CI.</p></section>
      <section class="content-section"><h2>Practise the release decision.</h2><p>In this model, release A is a known-good service. Release B passes a simplified build gate but contains a runtime regression. Deploying it changes the selected artifact; verification discovers the regression. Rollback selects A again and must itself be verified.</p><div class="diagram"><div class="diagram-head"><h3>A release is not complete at “deployed”</h3><span class="sim-label">Conceptual simulation</span></div><div class="diagram-body"><div class="release-track"><div class="release-card" data-release-card="A"><h4>Release A · previous</h4><code>digest-A (illustrative label)</code><p>Known-good runtime in this model.</p><span class="status-chip good">Recovery candidate</span></div><div class="release-card" data-release-card="B"><h4>Release B · candidate</h4><code>digest-B (illustrative label)</code><p>Build gate passes; seeded runtime regression.</p><span class="status-chip">Requires verification</span></div></div><div class="controls" aria-label="Simulated release controls"><button data-release="approve" type="button">Approve B</button><button data-release="deploy" type="button">Deploy B</button><button data-release="verify" type="button">Verify selected release</button><button data-release="rollback" type="button">Roll back to A</button><button data-release="reset" type="button">Reset model</button></div><p id="release-result" class="sim-state" role="status"></p></div><p class="diagram-caption">Digest labels are deliberately not valid image references. No workflow, approval, deployment or runtime test is executed.</p></div><p>Rollback is not time travel. Replacing the application image does not automatically undo database changes, messages or external side effects. The course rehearsal must preserve its stated compatibility assumptions. Record recovery constraints in the runtime contract and runbook.</p></section>
      <section class="content-section"><h2>Package a claim someone can challenge.</h2><p>The final Docker Delivery Pack brings together definitions, tests, evidence and deploy/rollback/backup/incident runbooks. It also records claims, risks, the incident analysis, contributions and disclosed AI assistance. Keep it traceable to the exact submitted commit.</p><div class="concept-grid three-columns"><article class="concept-card"><span class="index">40%</span><h3>TD1–TD5 evidence</h3><p>Five packs at 8% each. They build the habits and records the final release needs.</p></article><article class="concept-card"><span class="index">50%</span><h3>Final Delivery Pack</h3><p>A cumulative, reproducible delivery argument supported by tests and runtime evidence.</p></article><article class="concept-card"><span class="index">10%</span><h3>Individual defense</h3><p>Explain a claim, diagnose a fault or perform bounded recovery using the submitted work.</p></article></div><p>There is no participation bonus and no route-based ceiling. Both students must be able to explain and repair their submission. Automation checks executable facts; instructors assess reasoning, trade-offs and the limits of the evidence.</p></section>
      <section class="content-section"><h2>The bridge to Kubernetes is a contract.</h2><p>You are ready for the next module when you can state what one service needs from its runtime: immutable image, process and UID, ports, readiness, configuration, persistence, resource needs, shutdown, observability and recovery. That information travels into orchestration work.</p><p>Kubernetes adds controllers, scheduling, reconciliation and cluster concerns. This course does not ask you to produce Kubernetes manifests or claim that Compose makes a single host highly available. A clear single-host contract gives you something solid to orchestrate later.</p><div class="margin-note"><strong>Before the individual defense</strong>Ask your partner to choose one of your claims and challenge it. Point to the definition, replayable test, actual result and recovery evidence. If a link is missing, improve the pack before polishing its appearance.</div><p>Continue with the <a href="../reading/3_project/PROJECT_BRIEF.html">project requirements</a> and the final stages of the <a href="../project_portal/index.html">Project Portal</a>.</p></section>`,
    quiz: {
      question:
        "CI passed for image X, but runtime inspection shows image Y. The version endpoint looks plausible. What can you claim?",
      options: [
        "The release is verified because CI was green.",
        "The image identity disagreement must be resolved before CI evidence can support the running release.",
        "The version endpoint makes digest comparison unnecessary.",
      ],
      answer: 1,
      explanations: [
        "Green CI for X is not evidence that Y was tested. Trace the candidate, registry artifact and deployed runtime together.",
        "Correct. Establish which artifact is intended and which is running, correct the discrepancy, and repeat the required checks.",
        "An application response is one observation. It does not replace inspection of the actual selected image and its release identity.",
      ],
    },
    pdf: "CM6_cicd_release_and_kubernetes_handoff.pdf",
    sources: [
      [
        "GitHub Actions: publishing Docker images",
        "https://docs.github.com/en/actions/use-cases-and-examples/publishing-packages/publishing-docker-images",
      ],
      [
        "GitHub: working with the Container registry",
        "https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry",
      ],
      [
        "GitHub Actions: security hardening",
        "https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions",
      ],
      [
        "Docker Compose: production considerations",
        "https://docs.docker.com/compose/how-tos/production/",
      ],
      [
        "Kubernetes: controllers and desired state",
        "https://kubernetes.io/docs/concepts/architecture/controller/",
      ],
      ["Project requirements", "../reading/3_project/PROJECT_BRIEF.html"],
    ],
  },
];

const chapterContent = document.querySelector("#chapter-content");
const chapterList = document.querySelector("#chapter-list");
const storageKey = "esilv-docker-field-guide:v1:read";
let readChapters = new Set();
let persistentStorage = true;
let activeChapter = "welcome";
let destroyChapterModels = null;

function escapeText(value) {
  return String(value).replace(
    /[&<>"']/g,
    (character) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        character
      ],
  );
}

function restoreProgress() {
  try {
    const saved = JSON.parse(localStorage.getItem(storageKey) || "[]");
    if (Array.isArray(saved))
      readChapters = new Set(
        saved.filter((id) =>
          chapters.some((chapter) => chapter.id === id && id !== "welcome"),
        ),
      );
  } catch (_) {
    persistentStorage = false;
  }
  updateProgress();
}

function saveProgress() {
  try {
    localStorage.setItem(storageKey, JSON.stringify([...readChapters]));
  } catch (_) {
    persistentStorage = false;
  }
  updateProgress();
}

function updateProgress() {
  document.querySelector("#progress-count").textContent =
    `${readChapters.size} / 6`;
  document.querySelector("#progress").value = readChapters.size;
  document.querySelector("#storage-status").textContent = persistentStorage
    ? ""
    : "Browser storage is unavailable. Progress lasts only while this page stays open.";
  renderNavigation();
}

function renderNavigation() {
  chapterList.innerHTML = chapters
    .map(
      (chapter) =>
        `<li><a href="#${chapter.id}" aria-label="${chapter.number} ${chapter.nav}${readChapters.has(chapter.id) ? ", marked as read" : ""}"${activeChapter === chapter.id ? ' aria-current="page"' : ""}><span class="chapter-num">${chapter.number}</span><span class="nav-title">${chapter.nav}</span><span class="read-tick" aria-hidden="true">${readChapters.has(chapter.id) ? "✓" : ""}</span></a></li>`,
    )
    .join("");
}

function quizMarkup(chapter) {
  if (!chapter.quiz) return "";
  return `<section class="quiz" aria-labelledby="quiz-title"><p class="eyebrow">Pause & retrieve</p><h2 id="quiz-title">${chapter.quiz.question}</h2><form id="retrieval-form"><fieldset><legend>Choose an answer, then explain your reasoning.</legend>${chapter.quiz.options.map((option, index) => `<label><input type="radio" name="retrieval" value="${index}" required><span>${option}</span></label>`).join("")}</fieldset><button type="submit">Check my reasoning</button></form><div id="quiz-feedback" class="quiz-feedback" role="status"></div></section>`;
}

function renderChapter({ focus = false } = {}) {
  if (destroyChapterModels) {
    destroyChapterModels();
    destroyChapterModels = null;
  }
  const requested = window.location.hash.slice(1);
  const chapter =
    chapters.find((entry) => entry.id === requested) || chapters[0];
  activeChapter = chapter.id;
  const position = chapters.indexOf(chapter);
  const next = chapters[position + 1];
  const routeLinks = chapter.labPortal
    ? `<a href="../lab_portal/${chapter.labPortal.toUpperCase()}.html#work">See this in TD${chapter.number} instructions ↗</a><a href="../lab_portal/${chapter.labPortal.toUpperCase()}.html#engineer">Open Engineer Mode ↗</a><a href="../project_portal/index.html">Project route ↗</a>`
    : `<a href="../lab_portal/index.html">Open the lab portal ↗</a><a href="../project_portal/index.html">Open the project portal ↗</a>`;
  chapterContent.innerHTML = `<article><header class="chapter-header"><div class="chapter-kicker"><span>${chapter.id === "welcome" ? "A practical companion" : "Chapter " + chapter.number}</span><span>Build · Test · Observe · Recover</span></div><h1>${chapter.title}</h1><p class="standfirst">${chapter.subtitle}</p><div class="reading-meta"><span>${chapter.meta}</span>${chapter.pdf ? `<a href="../1_cm/final/${chapter.pdf}">Lecture PDF ↗</a>` : ""}${chapter.lecture ? `<a href="../1_cm/final/${chapter.lecture}">Lecture deck ↗</a>` : ""}</div><div class="companion-route-links" aria-label="Continue with course routes">${routeLinks}</div></header>${chapter.body}${quizMarkup(chapter)}<section class="sources" aria-labelledby="source-title"><h2 id="source-title">Read further · primary sources</h2><ol>${chapter.sources.map(([name, url]) => `<li><a href="${url}">${name}</a></li>`).join("")}</ol><p class="terminal-caption">External documentation can change. Use the course semester manifest and lab contract for the exact approved versions.</p></section><div class="chapter-actions">${chapter.id !== "welcome" ? `<button id="mark-read" class="mark-read" type="button" aria-pressed="${readChapters.has(chapter.id)}">${readChapters.has(chapter.id) ? "✓ Marked as read" : "Mark this chapter as read"}</button>` : '<span class="small-label">Ready when you are.</span>'}${next ? `<a class="next-link" href="#${next.id}">Next: ${next.nav} →</a>` : '<a class="next-link" href="../project_portal/index.html">See your project and defense readiness ↗</a>'}</div></article>`;
  document.title = `${chapter.number} · ${chapter.nav} — The Delivery Field Guide`;
  if (chapter.interactiveLead) {
    chapterContent.querySelector(".chapter-header").insertAdjacentHTML("afterend", chapter.interactiveLead);
  }
  chapterContent.querySelectorAll('.diagram-svg').forEach((svg) => {
    const scroll = document.createElement('div');
    scroll.className = 'diagram-scroll';
    scroll.tabIndex = 0;
    scroll.setAttribute('role', 'region');
    scroll.setAttribute('aria-label', 'Technical diagram; scroll horizontally on narrow screens');
    svg.before(scroll);
    scroll.append(svg);
    const hint = document.createElement('p');
    hint.className = 'mobile-diagram-hint';
    hint.textContent = 'Scroll the diagram sideways to inspect it. Keyboard: focus the diagram, then use the arrow keys.';
    scroll.before(hint);
  });
  renderNavigation();
  document.querySelector("#mark-read")?.addEventListener("click", (event) => {
    if (readChapters.has(chapter.id)) readChapters.delete(chapter.id);
    else readChapters.add(chapter.id);
    saveProgress();
    event.currentTarget.setAttribute(
      "aria-pressed",
      String(readChapters.has(chapter.id)),
    );
    event.currentTarget.textContent = readChapters.has(chapter.id)
      ? "✓ Marked as read"
      : "Mark this chapter as read";
  });
  document
    .querySelector("#retrieval-form")
    ?.addEventListener("submit", (event) => {
      event.preventDefault();
      const choice = Number(new FormData(event.currentTarget).get("retrieval"));
      const feedback = document.querySelector("#quiz-feedback");
      feedback.textContent = chapter.quiz.explanations[choice];
    });
  if (chapter.id === "welcome") setupRoutes();
  if (chapter.id === "foundations") setupLifecycle();
  if (chapter.id === "runtime") {
    setupNetwork();
    setupStorage();
  }
  if (chapter.id === "delivery") setupRelease();
  if (window.CourseModels) destroyChapterModels = window.CourseModels.autoMount(chapterContent);
  if (window.CourseExperience) window.CourseExperience.carryLinks(chapterContent);
  if (focus) {
    document.querySelector("#reading").focus({ preventScroll: true });
    document
      .querySelector("#reading")
      .scrollIntoView({ behavior: "auto", block: "start" });
  }
}

function setupRoutes() {
  const routes = {
    guided: [
      "Guided · Build confidence with checkpoints.",
      "Use the glossary, environment setup and command cards before each action. Compare the actual state at every checkpoint. Ask for help when a prerequisite fails; you can earn the same maximum grade as any other route.",
    ],
    independent: [
      "Independent · Work from the acceptance contract.",
      "Write a hypothesis and a diagnostic test before opening a walkthrough. Build your own sequence, preserve useful failed attempts, and use the same partner replay and evidence standard.",
    ],
    extension: [
      "Extension · Earn the right to go further.",
      "Complete and record every core gate first. Then explore an approved extension, such as rootless operation or measured recovery, with its own tests, limitations and recovery path. Extra tools cannot repair missing core evidence.",
    ],
  };
  function showRoute(route) {
    document.querySelector("#route-detail").innerHTML =
      `<strong>${routes[route][0]}</strong><p>${routes[route][1]}</p>`;
    document
      .querySelectorAll("[data-route]")
      .forEach((button) =>
        button.setAttribute(
          "aria-pressed",
          String(button.dataset.route === route),
        ),
      );
  }
  document
    .querySelectorAll("[data-route]")
    .forEach((button) =>
      button.addEventListener("click", () => showRoute(button.dataset.route)),
    );
  showRoute("guided");
}

function setupLifecycle() {
  let state = "absent";
  const messages = {
    absent:
      "State: not created. The image exists in this model, but there is no container instance. Create one to establish its runtime configuration.",
    created:
      "State: created. A container instance exists, but its main process has not started. Creation is not proof of a working service.",
    running:
      "State: running. The modeled main process is alive. You still need health, readiness and behavior checks in the real lab.",
    stopped:
      "State: stopped. The main process exited. This instance and its writable layer remain until removal; you can start the same instance again.",
  };
  function draw(extra = "") {
    document
      .querySelectorAll("[data-state]")
      .forEach((node) =>
        node.classList.toggle("active", node.dataset.state === state),
      );
    document.querySelector("#lifecycle-result").textContent =
      extra + messages[state];
    document.querySelector('[data-life="create"]').disabled =
      state !== "absent";
    document.querySelector('[data-life="start"]').disabled = ![
      "created",
      "stopped",
    ].includes(state);
    document.querySelector('[data-life="stop"]').disabled = state !== "running";
    document.querySelector('[data-life="remove"]').disabled = ![
      "created",
      "stopped",
    ].includes(state);
  }
  document.querySelectorAll("[data-life]").forEach((button) =>
    button.addEventListener("click", () => {
      const action = button.dataset.life;
      state = {
        create: "created",
        start: "running",
        stop: "stopped",
        remove: "absent",
        reset: "absent",
      }[action];
      draw(
        action === "remove"
          ? "The modeled container and its writable layer were removed. The image was retained. "
          : "",
      );
    }),
  );
  draw();
}

function setupNetwork() {
  const tunnel = document.querySelector("#tunnel-toggle");
  const result = document.querySelector("#network-result");
  tunnel.addEventListener("change", () => {
    document
      .querySelector("#network-front")
      .setAttribute("stroke", tunnel.checked ? "#155ed8" : "#a9472c");
    document
      .querySelector("#network-front")
      .setAttribute("stroke-dasharray", tunnel.checked ? "" : "5 5");
    result.textContent = tunnel.checked
      ? "Model changed: the approved SSH tunnel is available. Probe the laptop route to inspect the consequence."
      : "Model changed: no SSH tunnel. The host publication is still loopback-only; it has not become a public endpoint.";
  });
  document.querySelectorAll("[data-probe]").forEach((button) =>
    button.addEventListener("click", () => {
      const probe = button.dataset.probe;
      result.textContent =
        probe === "database"
          ? "MODEL RESULT: reachable. API and database share the intended network, so the API uses the database service name. In a real replay, DNS, port, process readiness and credentials all need verification."
          : probe === "public-db"
            ? "MODEL RESULT: no direct published database route. The model has no database host publication and assumes the intended firewall. This does not prove a real host’s exposure; test from the documented off-host origin."
            : tunnel.checked
              ? "MODEL RESULT: reachable through the SSH tunnel. The laptop request is forwarded to the lab host loopback publication and then the API. The API was not made publicly reachable."
              : "MODEL RESULT: not directly reachable from the laptop. lab host loopback is local to that host. Enable the modeled SSH tunnel to reach it by the course’s approved route.";
    }),
  );
}

function setupStorage() {
  let layer = [];
  let volume = [];
  let backup = null;
  let nextRecord = 1;
  const result = document.querySelector("#storage-result");
  function draw(message) {
    document.querySelector("#layer-records").innerHTML = layer.length
      ? layer.map((record) => `<span class="record">${record}</span>`).join("")
      : '<span class="empty-record">No sample records</span>';
    document.querySelector("#volume-records").innerHTML = volume.length
      ? volume.map((record) => `<span class="record">${record}</span>`).join("")
      : '<span class="empty-record">No sample records</span>';
    document.querySelector('[data-store="restore"]').disabled = backup === null;
    result.textContent = message;
  }
  document.querySelectorAll("[data-store]").forEach((button) =>
    button.addEventListener("click", () => {
      const action = button.dataset.store;
      let message;
      if (action === "write") {
        const record = "record-" + nextRecord++;
        layer.push(record);
        volume.push(record);
        message = `Model record ${record} was written to each location for comparison. These are two illustrative copies, not the course database layout.`;
      } else if (action === "recreate") {
        layer = [];
        message =
          "Container replaced: the previous writable layer is gone; the independent named volume is reattached with its existing records. This is persistence, not a backup test.";
      } else if (action === "backup") {
        backup = [...volume];
        message = `Model backup saved with ${backup.length} record(s). This copies page data only; it does not produce a database-consistent backup or checksum evidence.`;
      } else if (action === "delete") {
        volume = [];
        message =
          "The toy model volume was deleted and replaced by an empty one. Container replacement alone cannot recover the lost volume records. Only a previously saved model backup can restore them.";
      } else if (action === "restore") {
        volume = [...backup];
        message = `Model backup restored: ${volume.length} record(s). Changes made after that model backup are absent. In TD3, verify the actual restored database and application behavior.`;
      } else {
        layer = [];
        volume = [];
        backup = null;
        nextRecord = 1;
        message =
          "Fresh model. Write a sample record, save a model backup, then compare container replacement with volume loss.";
      }
      draw(message);
    }),
  );
  draw(
    "Fresh model. Write a sample record, then compare container replacement with volume loss. No data is written outside this page.",
  );
}

function setupRelease() {
  let selected = "A";
  let approved = false;
  let failedVerification = false;
  function draw(message) {
    document
      .querySelectorAll("[data-release-card]")
      .forEach((card) =>
        card.classList.toggle("active", card.dataset.releaseCard === selected),
      );
    document.querySelector('[data-release="approve"]').disabled =
      approved || selected === "B";
    document.querySelector('[data-release="deploy"]').disabled =
      !approved || selected === "B";
    document.querySelector('[data-release="rollback"]').disabled =
      selected !== "B" || !failedVerification;
    document.querySelector("#release-result").textContent =
      `Selected artifact: ${selected}. ${message}`;
  }
  document.querySelectorAll("[data-release]").forEach((button) =>
    button.addEventListener("click", () => {
      const action = button.dataset.release;
      if (action === "approve") {
        approved = true;
        draw(
          "B has a modeled approval. The running selection is still A. Approval has not deployed anything.",
        );
      } else if (action === "deploy") {
        selected = "B";
        failedVerification = false;
        draw(
          "B is now selected. Its runtime has not been verified. Run the verification step before claiming success.",
        );
      } else if (action === "verify") {
        failedVerification = selected === "B";
        draw(
          selected === "B"
            ? "MODEL VERIFICATION FAILED: the candidate has the seeded runtime regression. The previous compatible artifact A is available for rollback."
            : "MODEL VERIFICATION PASSED: A serves the expected behavior in this toy system. In real work, record the inspected image identity, regression results and recovery timing.",
        );
      } else if (action === "rollback") {
        selected = "A";
        approved = false;
        failedVerification = false;
        draw(
          "A was selected again. Rollback still needs verification; selecting an older artifact is not proof of successful recovery.",
        );
      } else {
        selected = "A";
        approved = false;
        failedVerification = false;
        draw(
          "A is the known-good starting point. Approve B, deploy it, verify it, then practise recovery.",
        );
      }
    }),
  );
  draw(
    "A is the known-good starting point. Approve B, deploy it, verify it, then practise recovery.",
  );
}

const searchable = chapters.map((chapter) => {
  const holder = document.createElement("div");
  holder.innerHTML = chapter.body;
  return {
    id: chapter.id,
    title: chapter.nav,
    text: `${chapter.nav} ${chapter.subtitle} ${holder.textContent}`.replace(
      /\s+/g,
      " ",
    ),
  };
});
document.querySelector("#search").addEventListener("input", (event) => {
  const query = event.target.value.trim().toLowerCase();
  const results = document.querySelector("#search-results");
  if (!query) {
    results.innerHTML = "";
    return;
  }
  const matches = searchable.filter((chapter) =>
    chapter.text.toLowerCase().includes(query),
  );
  results.innerHTML = matches.length
    ? `<p>${matches.length} chapter${matches.length === 1 ? "" : "s"} with “${escapeText(event.target.value.trim())}”</p>` +
      matches
        .map((chapter) => {
          const position = chapter.text.toLowerCase().indexOf(query);
          const start = Math.max(0, position - 32);
          const excerpt = chapter.text.slice(
            start,
            position + query.length + 70,
          );
          return `<a href="#${chapter.id}"><strong>${chapter.title}</strong><br><span>${start ? "…" : ""}${escapeText(excerpt)}…</span></a>`;
        })
        .join("")
    : '<p class="no-results">No chapter matched. Try a broader term or open the glossary.</p><a href="../reading/student_support/glossary.html">Open the glossary ↗</a>';
});

const resetDialog = document.querySelector("#reset-dialog");
document
  .querySelector("#reset-progress")
  .addEventListener("click", () => resetDialog.showModal());
document
  .querySelector("#cancel-reset")
  .addEventListener("click", () => resetDialog.close());
document.querySelector("#confirm-reset").addEventListener("click", () => {
  readChapters.clear();
  saveProgress();
  resetDialog.close();
  renderChapter();
});
document
  .querySelector("#print-chapter")
  .addEventListener("click", () => window.print());
document.querySelector(".skip-link").addEventListener("click", (event) => {
  event.preventDefault();
  document.querySelector("#reading").focus();
});
window.addEventListener("hashchange", () => renderChapter({ focus: true }));
restoreProgress();
renderChapter();
