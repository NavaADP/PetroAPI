"""Give each Flutter web release its own browser cache keys."""

from hashlib import sha256
from pathlib import Path
import re
import sys


def versioned_name(path: Path, content: bytes) -> str:
    digest = sha256(content).hexdigest()[:16]
    return f"{path.stem}.{digest}{path.suffix}"


def version_web(directory: Path) -> None:
    entry_path = directory / "main.dart.js"
    bootstrap_path = directory / "flutter_bootstrap.js"
    index_path = directory / "index.html"

    entry = entry_path.read_bytes()
    entry_name = versioned_name(entry_path, entry)
    bootstrap, entry_count = re.subn(
        r'("mainJsPath"\s*:\s*)"main\.dart\.js"',
        lambda match: f'{match[1]}"{entry_name}"',
        bootstrap_path.read_text(encoding="utf-8"),
    )
    if entry_count != 1:
        raise SystemExit("Expected one main.dart.js entry in Flutter's build config")

    bootstrap_content = bootstrap.encode("utf-8")
    bootstrap_name = versioned_name(bootstrap_path, bootstrap_content)
    index = index_path.read_text(encoding="utf-8")
    script = f'src="{bootstrap_path.name}"'
    if index.count(script) != 1:
        raise SystemExit("Expected one Flutter bootstrap script in index.html")

    # Keep the original paths available to readers of an older index.html.
    (directory / entry_name).write_bytes(entry)
    (directory / bootstrap_name).write_bytes(bootstrap_content)
    index_path.write_text(
        index.replace(script, f'src="{bootstrap_name}"'),
        encoding="utf-8",
    )


if __name__ == "__main__":
    version_web(Path(sys.argv[1]))
