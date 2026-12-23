#!/usr/bin/env python3
"""Put the site together: python3 site/build.py [--out _site]. The page, the COBOL and cobgl, unchanged."""
import argparse
import pathlib
import shutil

ROOT = pathlib.Path(__file__).resolve().parent.parent
SKIP = shutil.ignore_patterns("build.py", "check.mjs", "COMMIT")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="_site")
    out = pathlib.Path(ap.parse_args().out)
    shutil.rmtree(out, ignore_errors=True)
    shutil.copytree(ROOT / "site", out, ignore=SKIP)
    shutil.copytree(ROOT / "cob", out / "cob")
    shutil.copytree(ROOT / "vendor/cobgl", out / "cobgl", ignore=SKIP)
    print(f"built {out}")


if __name__ == "__main__":
    main()
