import json
import unittest

from fn.audit.sch_config_auditor import (
    audit_config,
    handle,
    validate_alarm,
    validate_bucket,
    validate_connector,
)

GOOD = {
    "connector": {
        "source_kind": "logging",
        "target_kind": "objectStorage",
        "batch_rollover_size_in_mbs": 100,
        "batch_rollover_time_in_ms": 420000,
        "object_name_prefix": "logs/",
    },
    "bucket": {"retention_days": 365, "access_type": "NoPublicAccess"},
    "alarm": {"namespace": "oci_service_connector_hub", "severity": "CRITICAL"},
}


class TestConnector(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_connector(dict(GOOD["connector"])), [])

    def test_wrong_source(self):
        self.assertTrue(validate_connector({**GOOD["connector"], "source_kind": "monitoring"}))

    def test_wrong_target(self):
        self.assertTrue(validate_connector({**GOOD["connector"], "target_kind": "streaming"}))

    def test_rollover_size_bounds(self):
        self.assertTrue(validate_connector({**GOOD["connector"], "batch_rollover_size_in_mbs": 101}))
        self.assertTrue(validate_connector({**GOOD["connector"], "batch_rollover_size_in_mbs": 0}))
        self.assertTrue(validate_connector({**GOOD["connector"], "batch_rollover_size_in_mbs": True}))

    def test_rollover_time_bounds(self):
        self.assertTrue(validate_connector({**GOOD["connector"], "batch_rollover_time_in_ms": 420001}))
        self.assertTrue(validate_connector({**GOOD["connector"], "batch_rollover_time_in_ms": 1000}))

    def test_prefix_must_end_with_slash(self):
        self.assertTrue(validate_connector({**GOOD["connector"], "object_name_prefix": "logs"}))
        self.assertTrue(validate_connector({**GOOD["connector"], "object_name_prefix": ""}))

    def test_non_dict(self):
        self.assertTrue(validate_connector(["x"]))


class TestBucket(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_bucket(dict(GOOD["bucket"])), [])

    def test_retention_floor(self):
        self.assertTrue(validate_bucket({**GOOD["bucket"], "retention_days": 364}))
        self.assertTrue(validate_bucket({**GOOD["bucket"], "retention_days": "365"}))

    def test_public_bucket_rejected(self):
        self.assertTrue(validate_bucket({**GOOD["bucket"], "access_type": "ObjectRead"}))


class TestAlarm(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_alarm(dict(GOOD["alarm"])), [])

    def test_wrong_namespace(self):
        self.assertTrue(validate_alarm({**GOOD["alarm"], "namespace": "oci_objectstorage"}))

    def test_weak_severity(self):
        self.assertTrue(validate_alarm({**GOOD["alarm"], "severity": "INFO"}))


class TestAuditAndHandle(unittest.TestCase):
    def test_good_config_passes(self):
        self.assertEqual(audit_config(dict(GOOD)), [])

    def test_missing_sections(self):
        self.assertTrue(audit_config({}))

    def test_handle_good(self):
        out = handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")

    def test_handle_bad(self):
        c = json.loads(json.dumps(GOOD))
        c["bucket"]["access_type"] = "ObjectRead"
        out = handle(json.dumps(c))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "fail")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("{oops")["ok"])

    def test_handle_non_object(self):
        self.assertFalse(handle(json.dumps([1]))["ok"])


if __name__ == "__main__":
    unittest.main()
