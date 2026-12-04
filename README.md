# oci-sch-log-archive

Move OCI **Logging** logs into a long-retention **Object Storage** bucket using
**Service Connector Hub** (SCH), the OCI built-in log shipping service. No
custom agents, no Functions: a `logging` -> `objectStorage` connector
batches log records and writes them to an archive bucket that carries a
time-based retention rule. Least-privilege IAM, plus a Monitoring alarm on
connector transfer errors. Plus a dependency-free Python auditor that checks an
SCH configuration JSON against operability guardrails.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually
run, in CI and locally:

- 24 Python unit + hygiene tests (`python -m unittest discover -s tests`)
- `terraform fmt -check -recursive`, `init -backend=false`, `validate`
- 7 offline `terraform test` runs against a mocked provider (no cloud calls)

The Python auditor runs offline against JSON documents. The bundled
`fn/sample_sch_config.json` is a SIMULATED, hand-written sample, clearly
labeled as such. Real deployment waits on tenancy credentials and explicit
approval; see the bottom of this README.

## Architecture

```
Audit/Custom logs -> Logging (log group + log)
                          |
                Service Connector Hub
                source: logging          target: objectStorage
                          |
               Object Storage archive bucket
               (retention rule: 1 year, batch rollover)
                          |
            Monitoring alarm on SchSourceTransferErrors
```

| Module | Resources |
|---|---|
| `storage` | archive bucket (`auto_tiering`), retention rule (365 days) |
| `logging` | log group + custom log |
| `connector` | `oci_sch_service_connector` with batch rollover (100 MB / 7 min) |
| `iam` | least-privilege policy: SCH reads log content, writes objects |
| `monitoring` | ONS topic + CRITICAL alarm on source transfer errors |

## Python tool: SCH config auditor

`fn/audit/sch_config_auditor.py` validates a connector configuration document:
source/target kinds, batch rollover bounds, retention floor, object name
prefix, alarm wiring. Pure standard library, no OCI SDK.

```sh
python fn/audit/sch_config_auditor.py < fn/sample_sch_config.json
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the Python test matrix
(3.10-3.12) and the Terraform gates above. Everything runs with no cloud
credentials.

## Real deployment path (not done yet)

1. Fill `terraform/environments/dev/terraform.tfvars` from `.example` (never commit it).
2. `terraform -chdir=terraform/environments/dev init && apply` with your own tenancy.
3. Put a real archive bucket name/namespace in tfvars; bucket names are tenancy-unique.
4. Only after a verified `apply` may anyone claim this is deployed. No Oracle
   confidential code or customer data is used anywhere in this repo.
