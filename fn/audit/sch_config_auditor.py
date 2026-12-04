"""Service Connector Hub config auditor (dependency-free).

Checks a log-archive connector configuration document (JSON) against
operability guardrails: source/target kinds, batch rollover bounds, retention
floor, object prefix, alarm wiring. Runs offline; input shape:

  {"connector": {"source_kind": "logging",
                 "target_kind": "objectStorage",
                 "batch_rollover_size_in_mbs": 100,
                 "batch_rollover_time_in_ms": 420000,
                 "object_name_prefix": "logs/"},
   "bucket": {"retention_days": 365, "access_type": "NoPublicAccess"},
   "alarm": {"namespace": "oci_service_connector_hub", "severity": "CRITICAL"}}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import json
import sys

MAX_ROLLOVER_MB = 100
MAX_ROLLOVER_MS = 420000
MIN_RETENTION_DAYS = 365


def validate_connector(c):
    """Return problems with the connector block."""
    if not isinstance(c, dict):
        return ["connector must be a JSON object"]
    problems = []
    if c.get("source_kind") != "logging":
        problems.append("source_kind must be logging, got %r" % c.get("source_kind"))
    if c.get("target_kind") != "objectStorage":
        problems.append("target_kind must be objectStorage, got %r" % c.get("target_kind"))
    mb = c.get("batch_rollover_size_in_mbs")
    if isinstance(mb, bool) or not isinstance(mb, (int, float)) or mb < 1 or mb > MAX_ROLLOVER_MB:
        problems.append("batch_rollover_size_in_mbs must be 1-%d" % MAX_ROLLOVER_MB)
    ms = c.get("batch_rollover_time_in_ms")
    if isinstance(ms, bool) or not isinstance(ms, (int, float)) or ms < 60000 or ms > MAX_ROLLOVER_MS:
        problems.append("batch_rollover_time_in_ms must be 60000-%d" % MAX_ROLLOVER_MS)
    prefix = c.get("object_name_prefix")
    if not isinstance(prefix, str) or not prefix or not prefix.endswith("/"):
        problems.append("object_name_prefix must be a non-empty path ending in /")
    return problems


def validate_bucket(b):
    """Return problems with the bucket block."""
    if not isinstance(b, dict):
        return ["bucket must be a JSON object"]
    problems = []
    days = b.get("retention_days")
    if isinstance(days, bool) or not isinstance(days, int) or days < MIN_RETENTION_DAYS:
        problems.append("retention_days must be at least %d" % MIN_RETENTION_DAYS)
    if b.get("access_type") != "NoPublicAccess":
        problems.append("bucket access_type must be NoPublicAccess")
    return problems


def validate_alarm(a):
    """Return problems with the alarm block."""
    if not isinstance(a, dict):
        return ["alarm must be a JSON object"]
    problems = []
    if a.get("namespace") != "oci_service_connector_hub":
        problems.append("alarm namespace must be oci_service_connector_hub")
    if a.get("severity") not in ("CRITICAL", "ERROR"):
        problems.append("alarm severity must be CRITICAL or ERROR")
    return problems


def audit_config(config):
    """Audit a parsed config and return a list of findings."""
    findings = []
    findings.extend(validate_connector(config.get("connector", {})))
    findings.extend(validate_bucket(config.get("bucket", {})))
    findings.extend(validate_alarm(config.get("alarm", {})))
    return findings


def handle(raw):
    """Entry point: raw JSON config -> result dict."""
    try:
        config = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(config, dict):
        return {"ok": False, "error": "config must be a JSON object"}
    findings = audit_config(config)
    return {
        "ok": True,
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
