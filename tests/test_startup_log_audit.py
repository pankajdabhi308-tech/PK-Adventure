import unittest
from validate_godot_startup_log import classify

class StartupLogAuditTests(unittest.TestCase):
    def test_native_signal_11_is_fatal(self):
        fatal, script, renderer = classify("handle_crash: Program crashed with signal 11")
        self.assertEqual(len(fatal), 1)
        self.assertFalse(script)
        self.assertFalse(renderer)

    def test_script_parse_error_is_classified(self):
        fatal, script, renderer = classify("SCRIPT ERROR: Parse Error: unexpected token")
        self.assertFalse(fatal)
        self.assertEqual(len(script), 1)
        self.assertFalse(renderer)

    def test_dummy_renderer_messages_are_diagnostic_not_native_crash(self):
        sample = 'ERROR: Parameter "m" is null.\\n at: mesh_get_surface_count (servers/rendering/dummy/storage/mesh_storage.h:120)\\nWARNING: ObjectDB instances leaked at exit'
        fatal, script, renderer = classify(sample)
        self.assertFalse(fatal)
        self.assertFalse(script)
        self.assertEqual(len(renderer), 3)

    def test_clean_log(self):
        self.assertEqual(classify("Godot Engine v4.3.stable"), ([], [], []))

if __name__ == "__main__":
    unittest.main()
