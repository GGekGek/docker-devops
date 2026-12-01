# Triage skeleton

Facts below come from evidence/TD05/vulnerabilities.json and sbom.cdx.json.
Judgement fields are left as <<...>> on purpose.
Scan artifact: /scan/api.tar
Mode: HIGH/CRITICAL: every group below must be triaged

## apt 3.0.3
- Severity and identifiers: HIGH; CVE-2026-109518
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.0.4; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## bsdutils 1:2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libacl1 2.3.2-2+b1
- Severity and identifiers: HIGH; CVE-2026-54369
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libapt-pkg7.0 3.0.3
- Severity and identifiers: HIGH; CVE-2026-109518
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.0.4; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libblkid1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## liblastlog2-2 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libmount1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libncursesw6 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libpcre2-8-0 10.46-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-103111
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 10.46-1~deb13u3; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libsmartcols1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libsqlite3-0 3.46.1-7+deb13u2
- Severity and identifiers: HIGH; CVE-2026-119373, CVE-2026-119374, CVE-2026-119379
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libssl3t64 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-107494, CVE-2026-124709
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libssl3t64 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libsystemd0 257.13-1~deb13u1
- Severity and identifiers: HIGH; CVE-2026-16742
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libtinfo6 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libudev1 257.13-1~deb13u1
- Severity and identifiers: HIGH; CVE-2026-16742
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libuuid1 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## libzstd1 1.5.7+dfsg-1
- Severity and identifiers: HIGH; CVE-2026-124851
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 1.5.7+dfsg-1+deb13u1; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## login 1:4.16.0-2+really2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## mount 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## ncurses-base 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## ncurses-bin 6.5+20250216-2
- Severity and identifiers: HIGH; CVE-2025-69720
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## openssl 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-107494, CVE-2026-124709
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## openssl 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## openssl-provider-legacy 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-107494, CVE-2026-124709
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## openssl-provider-legacy 3.5.7-1~deb13u2
- Severity and identifiers: HIGH; CVE-2026-84782
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 3.5.7-1~deb13u3; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## perl-base 5.40.1-6+deb13u1
- Severity and identifiers: HIGH; CVE-2026-9538
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: fix_deferred
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## util-linux 2.41.5-0+deb13u1
- Severity and identifiers: HIGH; CVE-2026-76642, CVE-2026-78408, CVE-2026-78409, CVE-2026-78410
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: no fix recorded by the scanner; scanner status: affected
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

## zlib1g 1:1.3.dfsg+really1.3.1-1+b1
- Severity and identifiers: HIGH; CVE-2026-85091
- Class and target: os-pkgs; /scan/api.tar (debian 13.7)
- Fix version: 1:1.3.dfsg+really1.3.1-1+deb13u1; scanner status: fixed
- Reached by this workload: <<yes / no / unknown, with the evidence file>>
- Attacker path: <<who can send what to which component>>
- Disposition: <<rebuild | mitigate | time-bounded accept>>
- Owner: <<name>>
- Review date: <<YYYY-MM-DD>>
- Residual risk: <<what remains after the disposition>>
- Evidence: <<files under evidence/TD05>>

