# Triage (release candidate D, rejected by the gate)

Facts come from `ci-artifact`/`first-candidate` gate files (`gate-critical-high-fixed.json`) and
`reachability.txt`. The judgement fields below were drafted on 2026-12-05 and are for the owner to
confirm. "Reached" means: a library of the package is mapped by a running process of the API container
(`reachability.txt`). It does NOT mean the vulnerability is exploitable: I did not analyse the vulnerable
code path of any CVE.

Common decision for all 8 components: **rebuild**. A fixed version exists for each one, and the
Dockerfile (`apt-get install --only-upgrade`, lines 38-42) now pins exactly these fixed versions. The
rebuilt candidate passed the CI gate in run 46657982206 (conclusion success, gate step passed). Candidate D
itself (`sha256:52bf8bc32da8...`) was never approved or deployed (`first-candidate/RESULT.md`).

## apt 3.0.3
- Severity and identifiers: HIGH; CVE-2026-109518
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.0.4
- Reached by this workload: no running process maps this package's files (`reachability.txt`: none); the files are present in the image
- Attacker path: no request path observed; an attacker would first need code execution inside the container (no shell is exposed by the API)
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; present-but-unused files carry low risk

## libapt-pkg7.0 3.0.3
- Severity and identifiers: HIGH; CVE-2026-109518
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.0.4
- Reached by this workload: no running process maps this package's files (`reachability.txt`: none); the files are present in the image
- Attacker path: no request path observed; an attacker would first need code execution inside the container (no shell is exposed by the API)
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; present-but-unused files carry low risk

## libpcre2-8-0 10.46-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-103111
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 10.46-1~deb13u3
- Reached by this workload: yes, a library of the package is mapped by a running process (/usr/lib/x86_64-linux-gnu/libpcre2-8.so.0.14.0; `reachability.txt`)
- Attacker path: a client of the API through the proxy (published on 127.0.0.1 only) sends requests handled by the Python process that loads this library. Whether a given request can trigger the CVE was not analysed
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; unfiltered findings without a fix remain (see TD05 scan)

## libssl3t64 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3
- Reached by this workload: yes, a library of the package is mapped by a running process (libcrypto.so.3 and libssl.so.3; `reachability.txt`)
- Attacker path: a client of the API through the proxy (published on 127.0.0.1 only) sends requests handled by the Python process that loads this library. Whether a given request can trigger the CVE was not analysed
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; unfiltered findings without a fix remain (see TD05 scan)

## libzstd1 1.5.7+dfsg-1
- Severity and identifiers: HIGH; CVE-2026-124851
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 1.5.7+dfsg-1+deb13u1
- Reached by this workload: yes, a library of the package is mapped by a running process (libzstd.so.1.5.7; `reachability.txt`)
- Attacker path: a client of the API through the proxy (published on 127.0.0.1 only) sends requests handled by the Python process that loads this library. Whether a given request can trigger the CVE was not analysed
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; unfiltered findings without a fix remain (see TD05 scan)

## openssl 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3
- Reached by this workload: no running process maps this package's files (`reachability.txt`: none); the files are present in the image
- Attacker path: no request path observed; an attacker would first need code execution inside the container (no shell is exposed by the API)
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; present-but-unused files carry low risk

## openssl-provider-legacy 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3
- Reached by this workload: no running process maps this package's files (`reachability.txt`: none); the files are present in the image
- Attacker path: no request path observed; an attacker would first need code execution inside the container (no shell is exposed by the API)
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; present-but-unused files carry low risk

## zlib1g 1:1.3.dfsg+really1.3.1-1+b1
- Severity and identifiers: HIGH; CVE-2026-85091
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 1:1.3.dfsg+really1.3.1-1+deb13u1
- Reached by this workload: yes, a library of the package is mapped by a running process (libz.so.1.3.1; `reachability.txt`)
- Attacker path: a client of the API through the proxy (published on 127.0.0.1 only) sends requests handled by the Python process that loads this library. Whether a given request can trigger the CVE was not analysed
- Disposition: rebuild (fixed version pinned in the Dockerfile)
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the pinned fixed version is in the image; unfiltered findings without a fix remain (see TD05 scan)

