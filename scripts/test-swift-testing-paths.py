#!/usr/bin/env python3
"""Check old/new Swift Testing layouts using compile-only synthetic Mach-O files."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

HELPER = Path(__file__).with_name("swift-testing-paths.sh").resolve()


class TestingPathsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fixtures = tempfile.TemporaryDirectory(prefix="CopySaver testing binaries ")
        root = Path(cls.fixtures.name)
        sdk = subprocess.check_output(["/usr/bin/xcrun", "--show-sdk-path"], text=True).strip()
        cls.legacy = root / "LegacyTesting"
        cls.modern = root / "ModernTesting"
        cls.interop = root / "lib_TestingInterop.dylib"

        def compile_library(output, source, *options):
            subprocess.run(["/usr/bin/xcrun", "clang", "-isysroot", sdk, "-dynamiclib", "-x", "c", "-", "-o", str(output), *options], input=source, text=True, check=True, capture_output=True)

        compile_library(cls.legacy, "int testing_fixture(void) { return 1; }")
        compile_library(cls.interop, "int interop_fixture(void) { return 2; }", "-Wl,-install_name,@rpath/lib_TestingInterop.dylib")
        compile_library(cls.modern, "extern int interop_fixture(void); int testing_fixture(void) { return interop_fixture(); }", "-L" + str(root), "-l_TestingInterop")

    @classmethod
    def tearDownClass(cls):
        cls.fixtures.cleanup()

    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="CopySaver developer fixture ")
        self.developer = Path(self.temporary.name)

    def tearDown(self):
        self.temporary.cleanup()

    def layout(self, modern=False, xcode=False, include_support=False):
        platform = self.developer / "Platforms/MacOSX.platform/Developer" if xcode else self.developer
        frameworks = platform / "Library/Developer/Frameworks" if not xcode else platform / "Library/Frameworks"
        framework = frameworks / "Testing.framework"
        framework.mkdir(parents=True)
        shutil.copyfile(self.modern if modern else self.legacy, framework / "Testing")
        if include_support:
            support = platform / "usr/lib"
            support.mkdir(parents=True)
            shutil.copyfile(self.interop, support / self.interop.name)
        return frameworks

    def resolve(self):
        script = 'set -euo pipefail\nsource "$1"\ncopysaver_testing_options "$2"\nprintf "%s\\0" "${testing_options[@]}"'
        return subprocess.run(["/bin/bash", "-c", script, "fixture", str(HELPER), str(self.developer)], capture_output=True)

    def test_legacy_command_line_tools_needs_no_interop(self):
        frameworks = self.layout()
        result = self.resolve()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(str(frameworks).encode(), result.stdout.split(b"\0"))
        self.assertEqual(result.stdout.count(b"-rpath"), 1)

    def test_legacy_xcode_needs_no_interop(self):
        frameworks = self.layout(xcode=True)
        result = self.resolve()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(str(frameworks).encode(), result.stdout.split(b"\0"))
        self.assertEqual(result.stdout.count(b"-rpath"), 1)

    def test_modern_command_line_tools_adds_support_rpath(self):
        self.layout(modern=True, include_support=True)
        result = self.resolve()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.count(b"-rpath"), 2)
        self.assertIn(str(self.developer / "usr/lib").encode(), result.stdout.split(b"\0"))

    def test_modern_xcode_adds_platform_support_rpath(self):
        frameworks = self.layout(modern=True, xcode=True, include_support=True)
        result = self.resolve()
        self.assertEqual(result.returncode, 0, result.stderr)
        paths = [Path(value.decode()).resolve() for value in result.stdout.split(b"\0") if value.startswith(b"/")]
        self.assertIn((frameworks / "../../usr/lib").resolve(), paths)

    def test_framework_adjacent_support_is_found(self):
        frameworks = self.layout(modern=True)
        support = frameworks.parent / "usr/lib"
        support.mkdir(parents=True)
        shutil.copyfile(self.interop, support / self.interop.name)
        result = self.resolve()
        self.assertEqual(result.returncode, 0, result.stderr)
        paths = [Path(value.decode()).resolve() for value in result.stdout.split(b"\0") if value.startswith(b"/")]
        self.assertIn(support.resolve(), paths)

    def test_required_missing_interop_is_an_error(self):
        self.layout(modern=True)
        result = self.resolve()
        self.assertEqual(result.returncode, 69)
        self.assertIn(b"requires lib_TestingInterop.dylib", result.stderr)

    def test_missing_framework_is_an_error(self):
        result = self.resolve()
        self.assertEqual(result.returncode, 69)
        self.assertIn(b"Testing.framework is missing", result.stderr)

    def test_unreadable_framework_binary_is_an_error(self):
        frameworks = self.layout()
        (frameworks / "Testing.framework/Testing").unlink()
        result = self.resolve()
        self.assertEqual(result.returncode, 69)


if __name__ == "__main__":
    unittest.main()
