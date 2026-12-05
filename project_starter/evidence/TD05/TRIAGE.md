# Triage (image under review b727f306..., scanned 2026-11-30)

Facts below come from evidence/TD05/vulnerabilities.json and sbom.cdx.json.
The judgement fields were drafted on 2026-12-05 and are for the owner to confirm. I did not analyse the vulnerable
code path of any CVE; "reached" below only ever means what a saved evidence file shows.
Scan artifact: /scan/api.tar
Mode: HIGH/CRITICAL: every group below must be triaged


Rules used for the draft:
- A fix exists (scanner status `fixed`): disposition **rebuild**. The pinned fixed versions are in the Dockerfile
  and the rebuilt candidate passed the CI gate (run 46657982206); see `../TD06/TRIAGE.md`, where reachability of
  these 8 packages was measured (`../TD06/reachability.txt`).
- No fix recorded: nothing to rebuild to. Disposition **time-bounded accept** until Debian publishes a fix,
  re-checked at each rebuild. Reachability is `unknown`: no reachability evidence for these packages was saved
  in TD05. Closing that gap: run `scripts/td05-reach-check.sh` on the unfixed packages and replace `unknown`.

## apt 3.0.3
- Severity and identifiers: HIGH; CVE-2026-109518
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.0.4; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## bsdutils 1:2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libacl1 2.3.2-2+b1
- Severity and identifiers: HIGH; CVE-2026-54369
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libapt-pkg7.0 3.0.3
- Severity and identifiers: HIGH; CVE-2026-109518
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.0.4; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## libblkid1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## liblastlog2-2 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libmount1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libncursesw6 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libpcre2-8-0 10.46-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-103111
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 10.46-1~deb13u3; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## libsmartcols1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libsqlite3-0 3.46.1-7+deb13u2
- Severity and identifiers: HIGH; CVE-2026-119373, CVE-2026-119374, CVE-2026-119379
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libssl3t64 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-107494, CVE-2026-124709
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libssl3t64 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## libsystemd0 257.13-1~deb13u1
- Severity and identifiers: HIGH; CVE-2026-16742
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libtinfo6 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libudev1 257.13-1~deb13u1
- Severity and identifiers: HIGH; CVE-2026-16742
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libuuid1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## libzstd1 1.5.7+dfsg-1
- Severity and identifiers: HIGH; CVE-2026-124851
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 1.5.7+dfsg-1+deb13u1; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## login 1:4.16.0-2+really2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## mount 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## ncurses-base 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## ncurses-bin 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## openssl 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-107494, CVE-2026-124709
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## openssl 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## openssl-provider-legacy 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-107494, CVE-2026-124709
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## openssl-provider-legacy 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

## perl-base 5.40.1-6+deb13u1
- Severity and identifiers: HIGH; CVE-2026-9538
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## util-linux 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: unknown: no reachability evidence saved for this package in TD05
- Attacker path: not established; a request reaching the API process is the only external path, and whether it can use this package was not analysed
- Disposition: time-bounded accept (no fixed version recorded by the scanner)
- Owner: Ewen
- Review date: 2026-12-19
- Residual risk: the vulnerability stays in the image until Debian publishes a fix; nothing local mitigates it beyond the hardening in the Controls section of `OBSERVATIONS.md`
- Evidence: `vulnerabilities.json`, `triage-candidates.txt` (scanner records no fixed version)

## zlib1g 1:1.3.dfsg+really1.3.1-1+b1
- Severity and identifiers: HIGH; CVE-2026-85091
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 1:1.3.dfsg+really1.3.1-1+deb13u1; scanner status: fixed
- Reached by this workload: see `../TD06/reachability.txt` (measured on the rebuilt image's package set): libssl3t64, libpcre2-8-0, libzstd1 and zlib1g are mapped by a running process; apt, libapt-pkg7.0, openssl and openssl-provider-legacy are not
- Attacker path: a client of the API through the proxy (127.0.0.1 only); for packages not mapped by a process, an attacker would first need code execution in the container
- Disposition: rebuild
- Owner: Ewen
- Review date: 2026-12-05
- Residual risk: none known once the fixed version is in the image (done in TD06)
- Evidence: `vulnerabilities.json`, `triage-candidates.txt`; fix confirmed by the Dockerfile pins and CI run 46657982206 (`../TD06/ci-artifact/gate-result.txt` is the rejected candidate; the green run is on GitHub)

