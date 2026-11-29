"use strict";
window.CourseData = {
  "labs": [
    {
      "id": 0,
      "title": "Make Docker work",
      "addition": "A working terminal and Docker Engine.",
      "hero": null,
      "alt": "Your terminal connects to the Docker engine.",
      "url": "lab_portal/TD00.html"
    },
    {
      "id": 1,
      "title": "Run one container",
      "addition": "A web container you can run, inspect and recreate.",
      "hero": "visual_assets/td_architectures/TD1_ARCHITECTURE/hero.png",
      "alt": "A pinned image creates a distinct web container. Browser traffic enters the Docker host through 127.0.0.1:8080, then reaches container port 8080. Stopping or removing that container does not remove its source image.",
      "url": "lab_portal/TD01.html"
    },
    {
      "id": 2,
      "title": "Build our application image",
      "addition": "Our own reproducible API image, identified by digest.",
      "hero": "visual_assets/td_architectures/TD2_ARCHITECTURE/hero.png",
      "alt": "Source and Dockerfile are build inputs. The API image is run and tested before publication. The registry stores the resulting artifact; digest D identifies its exact content.",
      "url": "lab_portal/TD02.html"
    },
    {
      "id": 3,
      "title": "Connect and recover data",
      "addition": "Private API-to-database connectivity and recoverable data.",
      "hero": "visual_assets/td_architectures/TD3_ARCHITECTURE/hero.png",
      "alt": "API calls PostgreSQL at postgres:5432 on a private network. Database files live in a named volume. A separate pg_dump backup is checked and restored into a clean, separate destination; persistence alone is not a backup.",
      "url": "lab_portal/TD03.html"
    },
    {
      "id": 4,
      "title": "Operate the complete application",
      "addition": "A complete Compose stack and a tested diagnosis.",
      "hero": "visual_assets/td_architectures/TD4_ARCHITECTURE/hero.png",
      "alt": "Only the proxy is published on host loopback. Proxy and API share the edge network; API and PostgreSQL share the data network. A failed proxy-to-API connection is highlighted as a possible 502 upstream failure, distinct from database readiness failure.",
      "url": "lab_portal/TD04.html"
    },
    {
      "id": 5,
      "title": "Harden the same application",
      "addition": "Least-privilege controls and reviewed supply-chain findings.",
      "hero": "visual_assets/td_architectures/TD5_ARCHITECTURE/hero.png",
      "alt": "The same application receives service-specific privilege limits while required temporary and database writes remain possible. A protected secret file is separate from the image. SBOM and scan results are tied to digest D and require human triage.",
      "url": "lab_portal/TD05.html"
    },
    {
      "id": 6,
      "title": "Release an exact image and roll back",
      "addition": "An immutable release, smoke tests and a known-good way back.",
      "hero": "visual_assets/td_architectures/TD6_ARCHITECTURE/hero.png",
      "alt": "CI builds once and publishes digest D. A human approves that digest; the target pulls and tests it. Passing tests retain D. Failure restores and verifies previous known-good digest P. Application rollback does not rewind database data.",
      "url": "lab_portal/TD06.html"
    }
  ]
};
