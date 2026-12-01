# Incident hypothesis (written before any repair)

## Symptom
- Request: GET http://127.0.0.1:8080/healthz through the proxy
- Observed: HTTP <status> at <timestamp from incident-start.txt>

## Evidence
- Proxy error log: <quote the relevant line, with the upstream address>
- API checked directly, bypassing the proxy: <results>
- PostgreSQL readiness: <result>

## Hypothesis
<one sentence: which hop fails and why>

## Alternative ruled out
- Alternative: <for example, the API or the database is down>
- Why it was ruled out: <the check and its result>

## Still unknown
<what these checks cannot tell>
